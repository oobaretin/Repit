# iOS local signing (Simulator & free Apple ID)

Production bundle ID **`com.repit.app`** needs a **paid Apple Developer Program** membership and an App ID you own. Until then, **Debug** builds use a personal dev bundle ID so Xcode can create provisioning profiles automatically.

| Build | App bundle ID | Widget bundle ID |
|-------|---------------|------------------|
| **Debug** (Simulator, local Run) | `com.oobaretin.repit.dev` | `com.oobaretin.repit.dev.RepitWidget` |
| **Release** (TestFlight, App Store) | `com.repit.app` | `com.repit.app.RepitWidget` |

## Xcode steps

1. Open **`ios/App/App.xcworkspace`** (not `.xcodeproj`).
2. Scheme: **App** → destination: **iPhone Simulator**.
3. **App** target → **Signing & Capabilities** → **Team:** your **Personal Team**.
4. Repeat for **RepitWidgetExtension** (same team).
5. If bundle IDs were changed in Xcode, keep the Debug values above or any unique `com.yourname.repit.dev`.
6. **Product → Clean Build Folder** (⇧⌘K) → **Run** (⌘R).

Debug widget builds use empty entitlements (no App Group) so a free Personal Team can sign. Widget ↔ app sync on a paid account uses `group.com.repit.app` in **Release** only.

## Common errors

| Message | Meaning |
|---------|---------|
| Bundle identifier cannot be registered | `com.repit.app` is not on your team — use **Debug** build or change to `com.oobaretin.repit.dev` in Signing. |
| No provisioning profiles for `com.repit.app` | You’re building **Release** or still signing with the production ID — select **Debug** in **Product → Scheme → Edit Scheme → Run**. |

Before App Store / TestFlight, enroll in the Developer Program, set **Release** signing to your team, and confirm **`com.repit.app`** in [Identifiers](https://developer.apple.com/account/resources/identifiers/list).