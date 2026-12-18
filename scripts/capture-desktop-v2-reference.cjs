// Run with Playwright available on NODE_PATH. Captures the window, excluding the
// documentation around it. The approved reference files remain untouched.
const { mkdir, readFile } = require("node:fs/promises");
const path = require("node:path");
const { pathToFileURL } = require("node:url");
const { chromium } = require("playwright");

async function main() {
    const root = path.resolve(__dirname, "..");
    const reference = path.join(root, "docs/design/desktop-v2/references");
    const output = path.join(root, "artifacts/screenshots/desktop-v2-reference");
    await mkdir(output, { recursive: true });
    const browser = await chromium.launch({
        executablePath: process.env.TERRIEFLOW_REFERENCE_BROWSER || undefined,
    });
    try {
        const page = await browser.newPage({
            viewport: { width: 1240, height: 900 },
            deviceScaleFactor: 1,
            reducedMotion: "reduce",
        });
        // Serve the exact embedded font files in place of the remote CSS.
        const fontDir = path.join(root, "apps/multicore-desktop/assets/fonts");
        const fontCss = (await Promise.all([
            ["Onest", "Onest-Variable.ttf", "100 900"],
            ["JetBrains Mono", "JetBrainsMono-Variable.ttf", "100 800"],
        ].map(async ([family, name, weight]) => {
            const bytes = await readFile(path.join(fontDir, name));
            return `@font-face{font-family:"${family}";font-weight:${weight};font-style:normal;src:url(data:font/ttf;base64,${bytes.toString("base64")}) format("truetype")}`;
        }))).join("\n");
        await page.route(/^https?:/, route => {
            if (route.request().url().startsWith("https://fonts.googleapis.com/css2?")) {
                return route.fulfill({ contentType: "text/css", body: fontCss });
            }
            return route.abort();
        });
        for (const theme of ["dark", "light"]) {
            const html = path.join(reference, `terrieflow-desktop-${theme}-v2.html`);
            await page.goto(pathToFileURL(html).href);
            const families = await page.evaluate(async () => {
                await document.fonts.ready;
                return Array.from(document.fonts, font => [font.family, font.status]);
            });
            if (!["Onest", "JetBrains Mono"].every(family =>
                families.some(([found, status]) => found === family && status === "loaded"))) {
                throw new Error(`Reference fonts failed to load for ${theme}: ${JSON.stringify(families)}`);
            }
            for (const [selector, width, height] of [
                [".win.w:not(.sm):not([style])", 1000, 620],
                [".win.w.sm", 850, 560],
            ]) {
                const window = page.locator(selector).first();
                await window.scrollIntoViewIfNeeded();
                const box = await window.boundingBox();
                if (!box || box.width !== width || box.height !== height) {
                    throw new Error(`Unexpected reference size for ${theme}: ${JSON.stringify(box)}`);
                }
                await page.screenshot({
                    path: path.join(output, `home-${theme}-${width}x${height}.png`),
                    animations: "disabled",
                    clip: { x: Math.round(box.x), y: Math.round(box.y), width, height },
                });
            }
            for (const [heading, name] of [
                ["Несколько подписок и добавление по ссылке", "subscriptions"],
                ["Вход в аккаунт и меню аккаунта", "email"],
            ]) {
                const section = page.locator("section.sec").filter({
                    has: page.getByRole("heading", { name: heading, exact: true }),
                });
                const window = section.locator(".win.m").first();
                await window.screenshot({
                    path: path.join(output, `stage4-${name}-${theme}.png`),
                    animations: "disabled",
                });
            }
            await page.setViewportSize({ width: 1700, height: 1000 });
            const settings = page.locator("section.sec").filter({
                has: page.getByRole("heading", { name: "Подключение, приложение, обновления, помощь", exact: true }),
            }).locator(".win.w");
            const compact = page.locator("section.sec").filter({
                has: page.getByRole("heading", { name: "Компактное окно: главная и настройки", exact: true }),
            }).locator(".win.w.sm").last();
            for (const [window, width, height] of [[settings, 1000, 620], [compact, 850, 560], [settings, 1500, 930]]) {
                if (width === 1500) {
                    // The documentation column clips wide examples. Move just the
                    // resized Windows sample into the browser viewport for capture.
                    await window.evaluate(element => {
                        const stage = element.closest(".stage");
                        Object.assign(stage.style, {
                            position: "fixed", top: "0", left: "0", width: "1500px",
                            height: "930px", padding: "0", border: "0", overflow: "visible",
                            zIndex: "99",
                        });
                        Object.assign(element.style, { width: "1500px", height: "930px" });
                    });
                }
                await window.scrollIntoViewIfNeeded();
                const box = await window.boundingBox();
                if (!box || box.width !== width || box.height !== height) {
                    throw new Error(`Unexpected settings reference size for ${theme}: ${JSON.stringify(box)}`);
                }
                await page.screenshot({
                    path: path.join(output, `stage5-settings-${theme}-${width}x${height}.png`),
                    animations: "disabled",
                    clip: { x: Math.round(box.x), y: Math.round(box.y), width, height },
                });
            }
            await settings.evaluate(element => element.closest(".stage").removeAttribute("style"));
            for (const [name, heading] of [
                ["status", "Компоненты, прокси для программ и журнал"],
                ["wizard", "Проверка, найденное и исправления"],
            ]) {
                const sample = page.locator("section.sec").filter({
                    has: page.getByRole("heading", { name: heading, exact: true }),
                }).locator(".win").first();
                for (const [width, height] of [[850, 560], [1000, 620], [1500, 930]]) {
                    await sample.evaluate((element, size) => {
                        const stage = element.closest(".stage");
                        Object.assign(stage.style, {
                            position: "fixed", top: "0", left: "0", width: `${size.width}px`,
                            height: `${size.height}px`, padding: "0", border: "0", overflow: "visible",
                            zIndex: "99",
                        });
                        Object.assign(element.style, { width: `${size.width}px`, height: `${size.height}px` });
                    }, { width, height });
                    await page.screenshot({
                        path: path.join(output, `stage6-${name}-${theme}-${width}x${height}.png`),
                        animations: "disabled",
                        clip: { x: 0, y: 0, width, height },
                    });
                }
                await sample.evaluate(element => element.closest(".stage").removeAttribute("style"));
            }
            for (const [name, heading] of [
                ["update", "Отключено, подписка заканчивается, вышло обновление"],
                ["expired", "Подписка аккаунта истекла"],
                ["modal", "Вход в аккаунт и меню аккаунта"],
            ]) {
                const sample = page.locator("section.sec").filter({
                    has: page.getByRole("heading", { name: heading, exact: true }),
                }).locator(".win").first();
                await sample.scrollIntoViewIfNeeded();
                const box = await sample.boundingBox();
                if (!box || box.width !== 1000 || box.height !== 620) throw new Error(`Unexpected feedback reference size for ${name}`);
                await page.screenshot({
                    path: path.join(output, `stage7-${name}-${theme}-1000x620.png`),
                    animations: "disabled",
                    clip: { x: Math.round(box.x), y: Math.round(box.y), width: 1000, height: 620 },
                });
            }
            await page.setViewportSize({ width: 1240, height: 900 });
        }
    } finally {
        await browser.close();
    }
}

main().catch(error => {
    console.error(error);
    process.exitCode = 1;
});
