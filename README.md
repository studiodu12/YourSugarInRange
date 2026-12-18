# YourSugarInRange - GCM xDrip

A Garmin watch face that shows your glucose, sent by **xDrip+** from your Android phone, alongside everyday information: time, heart rate, steps, battery and weather.

<p align="center">
  <img src="images/YourSugarInRange1.png" alt="Main screen" width="240">
  <img src="images/YourSugarInRange2.png" alt="Settings" width="240">
  <img src="images/YourSugarInRange3.png" alt="Settings" width="240">
</p>

> [!WARNING]
> **This watch face is not a medical device.** It is a display aid, provided for information only.
>
> - Do **not** make any medical decision (insulin dosing, treating a low, any treatment) based on what the watch shows. Always check with your glucose meter or your sensor's official app first.
> - Values can be **late, missing or wrong** (Bluetooth, phone, battery, sensor, third-party app, bugs).
> - The watch face does **not** raise any alarm for low or high glucose. It does not replace the alerts of your measurement system.
> - If in doubt, or if you have symptoms, check your glucose and contact a healthcare professional or emergency services.
>
> This software is provided "as is", without warranty of any kind. You use it **at your own risk**; the author accepts no liability for the consequences of its use, to the extent permitted by law.
>
> This project is not affiliated with, or endorsed by, Garmin, xDrip+, Dexcom or Abbott.

> [!IMPORTANT]
> - **Supported unit: mg/dL only** for now, even if xDrip+ is set to mmol/L.
> - **An Android phone is required** (xDrip+ and Garmin Connect).

## Contents

1. [Watch face features](#watch-face-features)
2. [Installing and configuring xDrip+](#installing-and-configuring-xdrip)
3. [Configuring the watch face](#configuring-the-watch-face)
4. [Troubleshooting](#troubleshooting)
5. [License and credits](#license-and-credits)

---

## Watch face features

### Glucose

| Element | Description |
|---|---|
| Value | Latest glucose received, in mg/dL |
| Trend arrow | Direction and speed of change (see below) |
| Delta | Change in glucose over about 10 minutes, for example `+8` or `-12` |
| Age | Time since the latest reading, for example `3min` (`+99min` beyond 99 minutes) |
| Graph | Recent history, with one line for the low threshold and one for the high threshold |

| Arrow | Meaning (as reported by xDrip+) |
|---|---|
| `↑↑` | Rising very fast |
| `↑` | Rising fast |
| `↗` | Rising slowly |
| `→` | Steady |
| `↘` | Falling slowly |
| `↓` | Falling fast |
| `↓↓` | Falling very fast |
| `x` | Trend unavailable or data too old |

**Old data:** when the latest reading is 20 minutes old or more, the value and delta are replaced by `--` and the arrow by `x`. Always check the age before reading a value.

**Graph:**
- dots or curve display;
- adjustable duration from 60 to 240 minutes, limited to the latest 80 readings (about 4h with one reading every 2-3 minutes);
- scale from 50 to 200 mg/dL, automatically extended if a value is above 200;
- values below 50 mg/dL are drawn at the bottom of the graph;
- in curve mode, the line is broken if more than 11 minutes of data are missing.

**Refresh:** the watch asks the phone for data **every 3-4 minutes**. The displayed value can therefore be several minutes behind xDrip+.

### General information

- **Time** in 12 h or 24 h format, and **date**
- **Heart rate**
- **Steps** for the day
- **Watch battery**: percentage and icon, green (above 50%), yellow (21 to 50%) or red (20% and below)
- **Weather**: icon and temperature in °C
- **Sun arc** at the bottom of the screen: night in blue, day in yellow, a white dot for the current time, and the time of the next sunrise or sunset
- **Decorative banner** in the colors of a flag of your choice

> If the watch does not know your location, sunrise and sunset times are calculated for Paris.

---

## Installing and configuring xDrip+

### How data flows

<p align="center">
  <img src="images/chart.png" alt="Chart" width="100%">
</p>

The phone must stay within Bluetooth range of the watch. With the default address, data is read directly on the phone, without going through any server on the Internet.

### Requirements

- An Android phone
- The **Garmin Connect** app, with your watch paired
- A continuous glucose sensor supported by xDrip+

### Step 1: install xDrip+

xDrip+ is a free, open-source app, independent of this watch face.

1. Download the APK from the [official releases page](https://github.com/NightscoutFoundation/xDrip/releases).
2. Install it (Android may ask you to allow installation from this source).
3. Set the **data source** matching your sensor, following the [xDrip+ documentation](https://xdrip.readthedocs.io/).
4. Check that glucose readings appear in xDrip+ before going further.

### Step 2: enable the web service

1. Open xDrip+.
2. Go to **Settings** → **Inter-app settings**.
3. Enable **xDrip Web Service**.
4. Leave **Open Web Service** **disabled**. It is not needed and would make your data reachable from other devices on the network.

Menu names may vary slightly depending on the xDrip+ version and language.

### Step 3: test

On the phone, open this address in the browser:

```
http://127.0.0.1:17580/sgv.json?count=3
```

Text containing `sgv`, `date` and `direction` fields should appear. If it does, xDrip+ is ready.

### Step 4: avoid background interruptions

In Android settings, disable battery optimization ("Unrestricted" mode) for **xDrip+** and for **Garmin Connect**. Otherwise Android may put them to sleep and the watch will stop receiving data.

---

## Configuring the watch face

1. Install **YourSugarInRange - GCM xDrip** from the Connect IQ Store.
2. Select it as the watch face on your watch.
3. Open its settings from the **Connect IQ** or **Garmin Connect** app (device → watch faces → YourSugarInRange → settings).
4. Save, then wait 5 minutes for the first data to arrive.

### Settings

| Setting | Possible values | Default |
|---|---|---|
| Server IP address | IP address | `127.0.0.1` |
| Server port | 1 to 65535 | `17580` |
| Flag | France, Italy, Germany, United States, United Kingdom, Spain, Australia, LGBT | France |
| Graph style | Dots or curve | Dots |
| Graph color | Blue, red, green, yellow, white | Red |
| Graph thickness | 1 to 5 | 1 |
| 12-hour format | On or off | Off (24 h) |
| Graph duration | 60 to 240 minutes | 240 |
| High threshold | 150 to 200 mg/dL | 180 |
| Low threshold | 60 to 100 mg/dL | 80 |

**With xDrip+ on the same phone, keep the address `127.0.0.1` and port `17580`.**

Thresholds are only used to draw the two lines on the graph. They do not trigger any alert. Choose them with your healthcare team.

---

## Troubleshooting

### The watch face shows `--`

1. Check that xDrip+ is receiving recent readings.
2. Repeat the [browser test](#step-3-test).
3. Check that Bluetooth is on and the watch is connected in Garmin Connect.
4. Check the IP address and port in the watch face settings.
5. Review [battery optimization](#step-4-avoid-background-interruptions).
6. Wait at least 5 minutes.

### The "HTTP Error" message appears

This message appears when no data has been received yet. Once data has been saved, a failure shows up as the **age** value increasing.

| Code | Likely cause | What to do |
|---|---|---|
| `-104` | No Bluetooth connection to the phone | Reconnect the watch |
| `-2` | The phone did not answer in time | Open Garmin Connect, restart Bluetooth |
| `-300` | Request timed out | Check xDrip+, the address and the port |
| `-400` | Unreadable response | Check that the xDrip web service is enabled, and the address and port |
| `404` | Address not found | Check the address and port |
| `-1` | Bluetooth or internal error | Restart the watch and the phone |

The meaning of other codes is in the [Garmin documentation](https://developer.garmin.com/connect-iq/api-docs/Toybox/Communications.html).

---

## Status and feedback
This watch face is still under development. Feature requests and bug reports are welcome and will be taken into account. To send one, please send an email at studiodu12@gmail.com or open an issue on GitHub.

---

## License and credits

This watch face is distributed under the **GNU General Public License v3.0** (or, at your option, any later version). See the [`LICENSE`](LICENSE) file.

It is based on the work of **Illya Byelkin** (Copyright (C) 2024, GPL v3) and was modified in 2026 by Studiodu12. Original project: https://github.com/IllyaByelkin/WatchYourSugar.

The complete source code of the published version is in this repository.