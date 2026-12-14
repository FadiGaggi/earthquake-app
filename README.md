# Earthquake App

Flutter app that shows earthquakes (magnitude 4 and higher) from the
[USGS Earthquake API](https://earthquake.usgs.gov).

- List of earthquakes with place, time, magnitude and alert colour
- Sorting by time or magnitude, ascending or descending
- Settings: start and end date, "Update Time Changes" button with a SnackBar
- Optional filter: only earthquakes within 300 km of your location
- State management with `provider` and `notifyListeners()`, no `setState()`

## Run

```
flutter pub get
flutter run
```

## Screenshots

| List | Settings |
|------|----------|
| <img src="screenshots/01_list.png" width="300"> | <img src="screenshots/02_settings.png" width="300"> |

| New dates | Sort dialog | Sorted by magnitude | Location filter |
|---|---|---|---|
| <img src="screenshots/03_list_new_dates.png" width="200"> | <img src="screenshots/04_sort.png" width="200"> | <img src="screenshots/05_sorted.png" width="200"> | <img src="screenshots/06_location.png" width="200"> |
