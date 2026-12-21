//! Connection permissions belong to the active subscription, never to a label,
//! a measured latency, or whichever profile happens to be active at login.
use super::{DesktopViewModel, UiState, home_mode_alias, safe_profile_id};
use std::time::{Duration, Instant};

#[derive(Debug, Copy, Clone, Default, PartialEq, Eq)]
pub(crate) enum ModePlan {
    #[default]
    Unknown,
    Checking,
    Expired,
    Lite,
    Standard,
    Pro,
}

#[derive(Debug, Copy, Clone, PartialEq, Eq)]
pub(crate) enum ModeAccess {
    Available,
    RequiresPremium,
    RequiresPro,
    TemporarilyUnavailable,
    Unknown,
    Checking,
}

// Only emit allowlisted names, never the untrusted cabinet field in logs.
fn tariff_name(raw: &str) -> &'static str {
    // The cabinet includes its icon in tariff_name. Strip at most one known
    // decoration. A family can be one character or a joined Unicode sequence.
    // Always check the full remaining name, including any suffix.
    let raw = raw.trim();
    let name = ["🛡", "🚀", "📱", "👪", "👨‍👩‍👧‍👦", "👨‍👩‍👦‍👦", "👨‍👩‍👧‍👧", "👨‍👩‍👧", "👨‍👩‍👦"]
        .iter()
        .find_map(|icon| raw.strip_prefix(icon))
        .map(|rest| rest.strip_prefix(['\u{fe0e}', '\u{fe0f}']).unwrap_or(rest))
        .unwrap_or(raw);
    match name
        .split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
        .to_ascii_lowercase()
        .as_str()
    {
        "lite" => "Lite",
        "premium" => "Premium",
        "family" => "Family",
        "premium pro" => "Premium Pro",
        "family pro" => "Family Pro",
        "" => "absent",
        _ => "unrecognized",
    }
}

impl ModePlan {
    pub(crate) fn confirmed(status: &str, tariff: &str) -> Self {
        match status {
            "expired" | "disabled" => Self::Expired,
            "active" => match tariff_name(tariff) {
                "Lite" => Self::Lite,
                "Premium" | "Family" => Self::Standard,
                "Premium Pro" | "Family Pro" => Self::Pro,
                _ => Self::Unknown,
            },
            _ => Self::Unknown,
        }
    }

    pub(super) fn allows_catalog_label(self, label: &str) -> bool {
        home_mode_alias(label).is_none_or(|i| self.access(i, true) == ModeAccess::Available)
    }

    // A probe timeout is display data. Only the catalog binding and plan
    // determine whether a mode can be selected.
    pub(crate) fn access(self, mode: usize, route_present: bool) -> ModeAccess {
        use ModeAccess::*;
        match (self, mode) {
            (Self::Expired, _) | (_, 4..) => TemporarilyUnavailable,
            (_, 0) => {
                if route_present {
                    Available
                } else {
                    TemporarilyUnavailable
                }
            }
            (Self::Unknown, _) => Unknown,
            (Self::Checking, _) => Checking,
            (Self::Lite, 1) => RequiresPremium,
            (Self::Lite | Self::Standard, 2 | 3) => RequiresPro,
            _ if route_present => Available,
            _ => TemporarilyUnavailable,
        }
    }
}

#[derive(Default, Clone, Copy, PartialEq, Eq)]
enum SourceProof {
    #[default]
    Unbound,
    Pending,
    Verified,
    NoMatch,
    LookupFailed,
    LinkUnavailable,
    StatusUnavailable,
}

impl SourceProof {
    fn reason(self) -> &'static str {
        match self {
            Self::Unbound => "unbound",
            Self::Pending => "awaiting-link",
            Self::Verified => "verified",
            Self::NoMatch => "no-exact-match",
            Self::LookupFailed => "lookup-failed",
            Self::LinkUnavailable => "link-unavailable",
            Self::StatusUnavailable => "status-unavailable",
        }
    }
}

// Independent proof has no persistence. Never populate this from profile-title,
// a route, or a cached account plan. The provider contract is pending approval.
#[derive(Clone, PartialEq, Eq)]
pub(super) struct SubscriptionTicket {
    profile: String,
    epoch: u64,
    generation: u64,
    updated: u64,
}

struct SubscriptionGrant {
    ticket: SubscriptionTicket,
    plan: ModePlan,
    until: Instant,
}

#[derive(Default)]
pub(super) struct ModeRights {
    subscription: Option<SubscriptionGrant>,
    subscription_generation: u64,
    pub(super) profile: Option<String>,
    // If the saved choice was rejected, do not connect to a different
    // default behind the user's back. An explicit valid selection clears it.
    pub(super) rejected_restore: bool,
    plan: ModePlan,
    generation: u64,
    authenticated: bool,
    known: bool,
    tariff: &'static str,
    status: &'static str,
    source: SourceProof,
    pub(super) until: Option<Instant>,
}

impl DesktopViewModel {
    pub(crate) fn bind_account_profile(&mut self, id: Option<&str>) {
        let rights = &mut self.mode_rights;
        rights.generation = rights.generation.wrapping_add(1);
        rights.profile = id.and_then(safe_profile_id);
        rights.source = if rights.profile.is_some() {
            SourceProof::Verified
        } else {
            SourceProof::Unbound
        };
    }

    pub(crate) fn update_mode_plan(&mut self, plan: ModePlan) {
        self.mode_rights.generation = self.mode_rights.generation.wrapping_add(1);
        self.mode_rights.plan = plan;
        self.mode_rights.until = Some(Instant::now() + Duration::from_secs(300));
    }

    pub(super) fn invalidate_subscription_grant(&mut self) {
        let r = &mut self.mode_rights;
        r.subscription = None;
        r.subscription_generation = r.subscription_generation.wrapping_add(1);
    }

    pub(super) fn subscription_ticket(&self) -> Option<SubscriptionTicket> {
        Some(SubscriptionTicket {
            profile: self.active_profile_id.clone()?,
            epoch: self.profile_epoch,
            generation: self.mode_rights.subscription_generation,
            updated: self.subscription.as_ref()?.updated_at_unix,
        })
    }

    // Only a trusted, subscription-scoped response can complete this lookup.
    // Until such a transport exists, only tests supply verified evidence.
    #[allow(dead_code)] // No trusted guest transport in the current API.
    pub(super) fn accept_subscription_proof(
        &mut self,
        ticket: SubscriptionTicket,
        status: &str,
        plan: &str,
        ttl: Duration,
    ) -> bool {
        if self.subscription_ticket().as_ref() != Some(&ticket) {
            return false;
        }
        self.invalidate_subscription_grant();
        let plan = match status {
            "disabled" | "expired" => ModePlan::Expired,
            "active" => match plan {
                "lite" => ModePlan::Lite,
                "premium" | "family" => ModePlan::Standard,
                "premium_pro" | "family_pro" => ModePlan::Pro,
                _ => ModePlan::Unknown,
            },
            _ => ModePlan::Unknown,
        };
        if ttl.is_zero() || plan == ModePlan::Unknown {
            return false;
        }
        self.mode_rights.subscription = Some(SubscriptionGrant {
            ticket: SubscriptionTicket {
                generation: self.mode_rights.subscription_generation,
                ..ticket
            },
            plan,
            until: Instant::now() + ttl.min(Duration::from_secs(300)),
        });
        true
    }

    fn subscription_plan(&self) -> Option<ModePlan> {
        let grant = self.mode_rights.subscription.as_ref()?;
        (Instant::now() < grant.until && self.subscription_ticket()? == grant.ticket)
            .then_some(grant.plan)
    }

    pub(crate) fn set_mode_authenticated(&mut self, authenticated: bool) {
        if self.mode_rights.authenticated != authenticated {
            self.invalidate_subscription_grant();
        }
        if !authenticated {
            let rights = &mut self.mode_rights;
            *rights = ModeRights {
                generation: rights.generation.wrapping_add(1),
                rejected_restore: rights.rejected_restore,
                subscription_generation: rights.subscription_generation.wrapping_add(1),
                ..Default::default()
            };
        }
        self.mode_rights.authenticated = authenticated;
    }

    pub(crate) fn record_mode_access(
        &mut self,
        access: &crate::account::AccountSubscriptionAccess,
    ) {
        if !self.mode_rights.authenticated {
            return;
        }
        // Preserve the known profile for the expired/restoring gate. A fresh
        // paid grant still requires a new successful source check below.
        self.update_mode_plan(ModePlan::confirmed(&access.status, &access.tariff_name));
        let rights = &mut self.mode_rights;
        rights.known = true;
        rights.tariff = tariff_name(&access.tariff_name);
        rights.source = SourceProof::Pending;
        rights.status = match access.status.as_str() {
            "active" => "active",
            "expired" => "expired",
            "disabled" => "disabled",
            "grace" => "grace",
            _ => "unrecognized",
        };
    }

    pub(crate) fn mode_access_unavailable(&mut self) {
        self.update_mode_plan(ModePlan::Unknown);
        self.mode_rights.known = false;
        self.mode_rights.source = SourceProof::StatusUnavailable;
    }

    pub(crate) fn mode_lookup_ticket(&self) -> Option<(u64, u64)> {
        let r = &self.mode_rights;
        (r.authenticated && r.known && r.source == SourceProof::Pending)
            .then_some((r.generation, self.profile_epoch))
    }

    pub(crate) fn finish_mode_lookup(
        &mut self,
        ticket: (u64, u64),
        result: Result<Option<String>, crate::daemon::DaemonError>,
    ) -> bool {
        if self.mode_lookup_ticket() != Some(ticket) {
            return false;
        }
        match result {
            Ok(Some(id)) => self.bind_account_profile(Some(&id)),
            Ok(None) => {
                self.bind_account_profile(None);
                self.mode_rights.source = SourceProof::NoMatch;
            }
            Err(_) => self.mode_rights.source = SourceProof::LookupFailed,
        }
        true
    }

    pub(crate) fn mode_link_unavailable(&mut self) {
        self.mode_rights.source = SourceProof::LinkUnavailable;
    }

    pub(crate) fn mode_diagnostics(&self) -> String {
        use std::fmt::Write;
        let r = &self.mode_rights;
        let matched = r.profile.is_some() && self.active_profile_id == r.profile;
        let effective = self.mode_plan();
        let reason = if !r.authenticated {
            "subscription-unverified"
        } else if r.plan == ModePlan::Checking {
            "checking"
        } else if !r.known {
            "status-unavailable"
        } else if r.source != SourceProof::Verified {
            r.source.reason()
        } else if self.active_profile_id.is_none() {
            "no-active-profile"
        } else if !matched {
            "profile-mismatch"
        } else if r.plan == ModePlan::Unknown && r.status != "active" {
            "status-not-active"
        } else if r.plan == ModePlan::Unknown {
            "tariff-unrecognized"
        } else if effective == ModePlan::Unknown {
            "stale"
        } else {
            "confirmed"
        };
        let mut text = format!(
            "authenticated={} status_confirmed={} status={} tariff_received={} tariff={} mapped={:?} effective={effective:?} account_profile={} active_profile={} match={} source={}\n",
            r.authenticated,
            r.known,
            r.status,
            r.known && r.tariff != "absent",
            r.tariff,
            r.plan,
            r.profile.is_some(),
            self.active_profile_id.is_some(),
            matched,
            r.source.reason()
        );
        let catalog = self.catalog_presentation();
        let bindings = super::home_mode_bindings(&catalog, matched);
        for (index, label) in ["auto", "speed", "youtube", "availability"]
            .iter()
            .enumerate()
        {
            let route_present = bindings.is_some_and(|(_, modes)| modes[index].is_some());
            let access = effective.access(index, route_present);
            let _ = write!(text, "{label}={access:?}");
            if access == ModeAccess::Unknown {
                let _ = write!(text, "({reason})");
            }
            text.push('\n');
        }
        text
    }

    pub(crate) fn mode_plan(&self) -> ModePlan {
        let rights = &self.mode_rights;
        // A linked account's revocation, expired proof or pending recheck
        // cannot be overridden by an independent cached grant.
        if rights.profile.is_some() && rights.profile == self.active_profile_id {
            return self.account_plan();
        }
        self.subscription_plan().unwrap_or_default()
    }

    fn account_plan(&self) -> ModePlan {
        let rights = &self.mode_rights;
        if rights.profile.is_none() || rights.profile != self.active_profile_id {
            return ModePlan::Unknown;
        }
        if rights.source != SourceProof::Verified
            && !matches!(rights.plan, ModePlan::Expired | ModePlan::Checking)
        {
            return ModePlan::Unknown;
        }
        if rights.plan != ModePlan::Expired && rights.until.is_none_or(|t| Instant::now() >= t) {
            return ModePlan::Unknown;
        }
        rights.plan
    }

    pub(crate) fn route_allowed(&self, group_id: &str, node_id: &str) -> bool {
        self.catalog_groups
            .iter()
            .find(|group| group.id == group_id)
            .and_then(|group| group.nodes.iter().find(|node| node.id == node_id))
            .is_some_and(|node| self.mode_plan().allows_catalog_label(&node.label))
    }

    pub(crate) fn connect_route_allowed(&self) -> bool {
        if self.mode_rights.rejected_restore || self.mode_plan() == ModePlan::Expired {
            return false;
        }
        if self
            .queued_selections
            .iter()
            .any(|q| !self.route_allowed(&q.group_id, &q.node_id))
        {
            return false;
        }
        if let Some(group) = self.catalog_groups.iter().find(|g| g.is_primary)
            && let Some(node) = group.nodes.iter().find(|n| n.selected)
        {
            return self.route_allowed(&group.id, &node.id);
        }
        // Before the catalog is ready there is no verified binding for a saved paid mode.
        !matches!(&self.state, UiState::Ready { node, .. }
            if home_mode_alias(node).is_some_and(|i| i > 0))
    }

    pub(crate) fn restore_ready_node(&mut self, node_id: &str) {
        if let Some(group) = self
            .catalog_groups
            .iter()
            .find(|g| g.is_primary && Some(&g.id) == self.selected_catalog_group.as_ref())
            && !self.route_allowed(&group.id, node_id)
        {
            self.mode_rights.rejected_restore = true;
            return;
        }
        let _ = self.begin_node_selection(node_id);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn tariff_cabinet_icons_require_a_known_full_name() {
        for (raw, expected) in [
            ("📱 Lite", "Lite"),
            ("🚀 Premium", "Premium"),
            (" 🚀️\u{a0}PREMIUM ", "Premium"),
            ("👪 Family", "Family"),
            ("👨‍👩‍👧‍👦 Family", "Family"),
            ("👨‍👩‍👧 Family", "Family"),
            ("🛡 Premium Pro", "Premium Pro"),
            ("🛡 Family Pro", "Family Pro"),
        ] {
            assert_eq!(tariff_name(raw), expected);
        }
        for raw in [
            "🛡 Lite Pro",
            "🚀 Premium Max",
            "🚀🛡 Family Pro",
            "👨‍👩‍👧‍👦 Family Pro+",
            "👪 Famiily",
            "📱 Trial Lite",
            "🚀 Premium 🚀",
        ] {
            assert_eq!(ModePlan::confirmed("active", raw), ModePlan::Unknown);
        }
    }

    #[test]
    fn tariff_cabinet_shield_is_decoration_not_a_grant() {
        for (name, expected) in [
            ("Lite", ModePlan::Lite),
            ("Premium", ModePlan::Standard),
            ("Family", ModePlan::Standard),
            ("Premium Pro", ModePlan::Pro),
            ("Family Pro", ModePlan::Pro),
        ] {
            for prefix in ["", "🛡 ", "🛡️ ", "🛡\u{fe0e}", "  🛡️\u{a0}"] {
                let decorated = format!("{prefix}{name}");
                assert_eq!(tariff_name(&decorated), name);
                assert_eq!(ModePlan::confirmed("active", &decorated), expected);
            }
        }
        for unknown in [
            "🛡️",
            "🛡️ Family Pro Max",
            "🛡️ Not Family Pro",
            "🛡️ Family Pro+",
            "🛡️🛡️ Family Pro",
            "Family 🛡️ Pro",
            "Family Pro 🛡️",
            "❌ Family Pro",
        ] {
            assert_eq!(ModePlan::confirmed("active", unknown), ModePlan::Unknown);
        }
        assert_eq!(
            ModePlan::confirmed("grace", "🛡️ Family Pro"),
            ModePlan::Unknown
        );
        assert_eq!(
            ModePlan::confirmed("expired", "🛡️ Family Pro"),
            ModePlan::Expired
        );
    }

    #[test]
    fn tariff_status_and_technical_failures_are_independent() {
        for status in ["grace", "pending", "unknown"] {
            let plan = ModePlan::confirmed(status, "Family Pro");
            assert_eq!(plan.access(1, true), ModeAccess::Unknown);
            assert_eq!(plan.access(0, true), ModeAccess::Available);
        }
        assert_eq!(
            ModePlan::confirmed("active", " Family  PRO "),
            ModePlan::Pro
        );
        assert_eq!(ModePlan::Lite.access(1, false), ModeAccess::RequiresPremium);
        assert_eq!(ModePlan::Checking.access(1, true), ModeAccess::Checking);
        assert_eq!(
            ModePlan::Pro.access(1, false),
            ModeAccess::TemporarilyUnavailable
        );
        assert_eq!(
            ModePlan::Expired.access(0, true),
            ModeAccess::TemporarilyUnavailable
        );
    }
}
