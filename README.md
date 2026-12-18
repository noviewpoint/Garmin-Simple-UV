# Garmin Simple UV App

A minimal Connect IQ watch app that displays the current UV index for the Garmin Venu 3S.

## Features
- Requests a one-shot GPS fix from the watch.
- Fetches the current UV index for the coordinates using Open-Meteo.
- Displays the UV value and risk category.
- Shows status messages for GPS and network errors.

## Requirements
- Garmin Connect IQ SDK
- Visual Studio Code with the Monkey C extension
- Garmin Connect Mobile paired with the watch for internet requests

## Build
1. Open this directory in Visual Studio Code.
2. Select your Connect IQ SDK in the Monkey C extension.
3. Generate a developer key if needed.
4. Build and run for the Venu 3S simulator or device.

## Data source
Current conditions are retrieved from [Open-Meteo](https://open-meteo.com/) using the Forecast API's `current=uv_index` variable. No API key is required for non-commercial use; review Open-Meteo's terms for your intended distribution.

The value is a model-based estimate, not a UV sensor measurement. Requests use Garmin Connect Mobile as the internet bridge.

## Permissions
- `Positioning`: obtain the watch's current coordinates.
- `Communications`: request UV data through the paired phone.

## UV risk categories
| UV index | Category |
|---:|---|
| 0–2 | Low |
| 3–5 | Moderate |
| 6–7 | High |
| 8–10 | Very high |
| 11+ | Extreme |

## License
MIT. See [LICENSE](LICENSE).
