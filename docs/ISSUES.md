# Bugs reported in the original project

A pass over the 100 issues in dshawshank/APP-android_arm64 as of December 28, 2026. Most were sorted by
title; only #84 and #98 were read in full. None of this has been confirmed on a phone yet: **everything in
the first two tables needs testing** before it can be called fixed.

## Fixed by the patches in this repository

| Issues | Problem | Change |
| --- | --- | --- |
| #97 | The keyboard takes up too much space | Buttons for height (100, 80, 62%) and transparency, remembered until the app closes |
| #79 | Text fields lock up the app with a Bluetooth keyboard | The on-screen keyboard does not open while a hardware one is connected |
| #23, #48 | No way to right-click | Hold a finger still for half a second |

Found while reviewing the base code, with no issue: no keyboard opened on text fields, renders to the
default path were lost, and other apps could run Python inside Blender.

## Addressed by changing the base

| Issues | Problem | Why it should change |
| --- | --- | --- |
| #3, #6, #7, #12, #13, #17, #19, #22, #34, #45, #46, #55, #63, #66, #68, #69, #70, #77, #80, #81, #82, #86, #91, #94, #95, #99 | Black meshes; missing text, icons, grid, gizmos or curves; EEVEE | Drawing no longer comes from 3.6: it uses Vulkan, with fixes per GPU vendor |
| #71 | Grease Pencil | The base fixes strokes on Mali GPUs |
| #30, #73, #74, #85 | Windows that cannot be closed | Android only provides one window, so they now open inside it |
| #2, #20, #32, #58, #76, #98 | Black screen or lost work when switching apps | The surface is recreated on return and the session is saved on leaving. If Android closes the app: **File > Recover > Last Session** |
| #53, #84 | The letter "t" could not be typed | The keyboard is a different one |
| #1, #8, #25, #31 | Pen, selection and sculpt brushes | Pen input with pressure, and a mode for drawing with a finger |
| #4, #10, #11, #16, #24, #26, #29, #54, #57, #83, #87 | Crashes on start, editing, importing or rendering | Different code; each one has to be checked |
| #59, #75 | Toolbars do not fit on the screen | They scroll with a finger |
| #14, #36, #41, #61, #65, #89, #90, #93 | Old version | Blender 5.3.1 |
| #15, #27, #103 | Missing code, or it cannot be built | Everything is built from this repository on GitHub Actions |
| #33, #35, #37, #42, #43, #56, #60, #92 | Download or installation fails | New APK, with its SHA-256 in each release |
| #9, #39, #50 | An antivirus flags it | The APK is built from scratch, in the open |

## Still open

| Issues | Problem | Situation |
| --- | --- | --- |
| #51, #88, #100 | Add-ons that do not install | Pure Python ones should work. Those with binaries need an Android version |
| #38, #47 | Low-end devices | It cannot start without Vulkan |
| #49 | libadrenotools | The base can use Mesa Turnip, but this build does not include it |
| #52, #79 | Bluetooth keyboards and mice | They work, but a hardware keyboard types as if it were US English, without accents |
| #67 | 3Dconnexion SpaceMouse | Not supported |
| #28 | 32-bit | Not supported by Blender |
| #21, #64 | Blender 2.79, Windows tablets | Outside this project |

The rest (#5, #18, #40, #62, #72, #78, #96) are thank-you notes or do not say in the title what fails.
