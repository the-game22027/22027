# Wireless debugging and `adb reverse`
> The phone reaches the laptop's backend through the ADB connection, so the app can keep calling `localhost:3000`.

**Problem:** on the phone, `localhost` is the phone itself. The backend runs on the laptop, so the app's `http://localhost:3000` (`config/dev.json`) finds nothing there.

**How (in order):**
1. **Pair once:** Developer options › Wireless debugging › pair with a code. Phone and laptop swap keys, so later connections are trusted with no cable and no code.
2. **Find and connect:** the phone announces itself on the Wi-Fi over mDNS (`_adb-tls-connect._tcp`, an IP and a port that changes). The `adb` server on the laptop connects to `adbd` on the phone over TLS.
3. **`adb reverse tcp:3000 tcp:3000`:** the phone's `adbd` listens on its own port 3000 and carries each connection back over the ADB link to the laptop's port 3000. HTTP and the battle WebSocket both go through.
4. **`flutter run`:** builds the APK (flavor `dev`, values from `--dart-define-from-file`), installs and starts it through ADB, then attaches to the Dart VM Service for hot reload and logs. ADB carries that too.

```
app → phone:3000 → adbd ══ Wi-Fi/TLS ══ adb server → laptop:3000 → NestJS
```

**Watch out:** the reverse rule lives with the connection. When Wi-Fi drops or the phone reconnects, run `adb reverse` again; the app shows "server down" otherwise. The other way, the laptop's LAN IP in `apiBaseUrl`, needs cleartext HTTP allowed, a firewall opening and a new address on every network.

**Check yourself:** why not `adb forward` instead?
<details><summary>Answer</summary>`forward` goes the other way: a port on the laptop reaches a server on the phone (Flutter uses it for the VM Service). Here the client is on the phone and the server on the laptop, so it's `reverse`.</details>
