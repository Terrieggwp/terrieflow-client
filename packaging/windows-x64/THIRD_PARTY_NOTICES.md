# Third-party notices

TerrieFlow Client contains executable builds and statically linked libraries
from independent upstream projects. TerrieFlow does not claim ownership of
those projects or their marks.

## Xray-core

- Project: XTLS/Xray-core
- Version/tag: v26.9.30
- Commit: `b26a91de4f3294e26a0ad0a970b81a386a41f789`
- License: Mozilla Public License 2.0 (included as
  `licenses/Xray-core-MPL-2.0.txt`)
- Pinned source snapshot:
  `https://github.com/XTLS/Xray-core/archive/b26a91de4f3294e26a0ad0a970b81a386a41f789.zip`
- Observed source snapshot SHA-256:
  `eb89ddcf9d2eb622efa6bb45c1f04ab8f2b52af81d891f05ba7e23ac57cd8a8b`

## mihomo

- Project: MetaCubeX/mihomo
- Version/tag: v1.19.32
- Commit: `88dcbf7f1614a67c3b36b848ee3592dfa92ada36`
- License: GNU General Public License version 3 only (included as
  `licenses/mihomo-GPL-3.0.txt`)
- Pinned source snapshot:
  `https://github.com/MetaCubeX/mihomo/archive/88dcbf7f1614a67c3b36b848ee3592dfa92ada36.zip`
- Observed source snapshot SHA-256:
  `63ad2b98fb7a1067422af350a172e2c656c45a2564d0202b5181c6dc4cc7dd30`
- Modified: the bundled Mihomo is built by TerrieFlow Client from that snapshot plus three REALITY
  patches (configurable client version, adaptive X25519MLKEM768 key share, `reality-mlkem` /
  `reality-client-version` config keys), taken unmodified from SlothClash by Nemu-x
  (`https://github.com/Nemu-x/SlothClash`, commit `9a09ac799e9c63ed170cbbc039670be65311afff`,
  `core/patches/mihomo/`, GPL-3.0). The modified program is distributed under the same GNU GPL
  version 3. The patches, their SHA-256 pins and the build script are in the TerrieFlow Client source
  (`packaging/mihomo-patches/`, `scripts/build-mihomo.sh`).
- Corresponding source: every release attaches `mihomo-source.zip`, the complete patched source
  tree that was compiled, with the patches, the pin manifest and the build script under
  `MULTICORE-BUILD/`.

## Onest and JetBrains Mono fonts

The desktop UI embeds the unmodified variable fonts from Google Fonts revision
`5bd87dfc525c8a0d1d8529d3684716e00c3fc59a`. Both are licensed under OFL-1.1.

### Onest — upstream notice

```text
Copyright 2021 The Onest Project Authors (https://github.com/googlefonts/onest)

This Font Software is licensed under the SIL Open Font License, Version 1.1.
This license is copied below, and is also available with a FAQ at:
https://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded,
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

### JetBrains Mono — upstream notice

```text
Copyright 2020 The JetBrains Mono Project Authors (https://github.com/JetBrains/JetBrainsMono)

This Font Software is licensed under the SIL Open Font License, Version 1.1.

This license is copied below, and is also available with a FAQ at: https://scripts.sil.org/OFL


-----------------------------------------------------------
SIL OPEN FONT LICENSE Version 1.1 - 26 February 2007
-----------------------------------------------------------

PREAMBLE
The goals of the Open Font License (OFL) are to stimulate worldwide
development of collaborative font projects, to support the font creation
efforts of academic and linguistic communities, and to provide a free and
open framework in which fonts may be shared and improved in partnership
with others.

The OFL allows the licensed fonts to be used, studied, modified and
redistributed freely as long as they are not sold by themselves. The
fonts, including any derivative works, can be bundled, embedded,
redistributed and/or sold with any software provided that any reserved
names are not used by derivative works. The fonts and derivatives,
however, cannot be released under any other type of license. The
requirement for fonts to remain under this license does not apply
to any document created using the fonts or their derivatives.

DEFINITIONS
"Font Software" refers to the set of files released by the Copyright
Holder(s) under this license and clearly marked as such. This may
include source files, build scripts and documentation.

"Reserved Font Name" refers to any names specified as such after the
copyright statement(s).

"Original Version" refers to the collection of Font Software components as
distributed by the Copyright Holder(s).

"Modified Version" refers to any derivative made by adding to, deleting,
or substituting -- in part or in whole -- any of the components of the
Original Version, by changing formats or by porting the Font Software to a
new environment.

"Author" refers to any designer, engineer, programmer, technical
writer or other person who contributed to the Font Software.

PERMISSION & CONDITIONS
Permission is hereby granted, free of charge, to any person obtaining
a copy of the Font Software, to use, study, copy, merge, embed, modify,
redistribute, and sell modified and unmodified copies of the Font
Software, subject to the following conditions:

1) Neither the Font Software nor any of its individual components,
in Original or Modified Versions, may be sold by itself.

2) Original or Modified Versions of the Font Software may be bundled,
redistributed and/or sold with any software, provided that each copy
contains the above copyright notice and this license. These can be
included either as stand-alone text files, human-readable headers or
in the appropriate machine-readable metadata fields within text or
binary files as long as those fields can be easily viewed by the user.

3) No Modified Version of the Font Software may use the Reserved Font
Name(s) unless explicit written permission is granted by the corresponding
Copyright Holder. This restriction only applies to the primary font name as
presented to the users.

4) The name(s) of the Copyright Holder(s) or the Author(s) of the Font
Software shall not be used to promote, endorse or advertise any
Modified Version, except to acknowledge the contribution(s) of the
Copyright Holder(s) and the Author(s) or with their explicit written
permission.

5) The Font Software, modified or unmodified, in part or in whole,
must be distributed entirely under this license, and must not be
distributed under any other license. The requirement for fonts to
remain under this license does not apply to any document created
using the Font Software.

TERMINATION
This license becomes null and void if any of the above conditions are
not met.

DISCLAIMER
THE FONT SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO ANY WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT
OF COPYRIGHT, PATENT, TRADEMARK, OR OTHER RIGHT. IN NO EVENT SHALL THE
COPYRIGHT HOLDER BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER LIABILITY,
INCLUDING ANY GENERAL, SPECIAL, INDIRECT, INCIDENTAL, OR CONSEQUENTIAL
DAMAGES, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING
FROM, OUT OF THE USE OR INABILITY TO USE THE FONT SOFTWARE OR FROM
OTHER DEALINGS IN THE FONT SOFTWARE.
```

## Twemoji Mozilla font

- Project: Mozilla/twemoji-colr
- Release: v0.7.0
- Source: `https://github.com/mozilla/twemoji-colr`
- Font/code license: Apache License 2.0
- Emoji artwork license: CC BY 4.0
- Artwork attribution: Emoji artwork by the Twemoji project
- Font packaging attribution: Twemoji Mozilla COLR/CPAL font packaging by Mozilla
- License reference: `https://creativecommons.org/licenses/by/4.0/`

## Noto Emoji 3D images

- Project: googlefonts/noto-emoji (`3D/png/72`, commit `e20cbc2bbec1926686be9f9bee7d1d2cfa1fea0e`)
- Source: `https://github.com/googlefonts/noto-emoji`
- License: image resources Apache License 2.0; fonts SIL Open Font License 1.1
  (bundled as `assets/emoji/LICENSE`); flag images are public domain or
  otherwise exempt from copyright
- Use: every emoji rescaled to 40px WebP and embedded in the desktop app so
  colour emoji render without GPU font support

## Skia graphics library

- Project: Google Skia, as packaged by rust-skia (`rust-skia/skia`, tag `m150-0.98.1`,
  commit `90af6f5c5a3ed8788b805fe6ca3fcdf28c2c2bc9`) and linked through `skia-safe` /
  `skia-bindings` 0.99.0 (MIT)
- License: BSD 3-Clause ("Copyright (c) 2011 Google Inc."); the full text is
  included as `licenses/Skia-BSD-3-Clause.txt`
- Use: the desktop app's renderer (Slint's Skia renderer on Direct3D 12); built from
  the pinned source by `scripts/build-skia-binaries.ps1` and linked statically
- Statically linked Skia dependencies, each under its own permissive license recorded
  in the pinned source's `third_party/externals`: HarfBuzz (MIT), ICU (Unicode
  License v3), libpng (libpng license), zlib (zlib license), libjpeg-turbo (IJG/BSD),
  expat (MIT), Wuffs (Apache 2.0), SPIRV-Cross (Apache 2.0), D3D12 Memory Allocator (MIT)

## Rust update-bundle libraries

- `sha2` by the RustCrypto Developers — MIT OR Apache-2.0
- `zip` by the zip-rs contributors — MIT

Their source and license metadata are recorded by Cargo.lock and the linked
upstream repositories. Every package in the locked Cargo dependency graph
declares a license expression or license file; this short notice highlights the
libraries used directly by the update-bundle implementation.

The GitHub commit URLs and recorded hashes are provenance records. Release assets
also include immutable corresponding-source archives for Xray-core and the
patched Mihomo tree. Those archives must remain available for the required offer
period. This notice is technical documentation and does not replace legal review.
