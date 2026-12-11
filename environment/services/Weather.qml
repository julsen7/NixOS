pragma Singleton

import QtQuick
import Quickshell
import qs.config

// Data from open-meteo.com. Location is set in Config.qml.
Singleton {
    id: root

    property bool loaded: false
    property string description: "Wetter lädt..."
    property string icon: "󰖐"
    property string temp: "--°C"
    property string sunrise: "--:--"
    property string sunset: "--:--"
    property string feelsLike: "--°C"
    property string high: "--°C"
    property string low: "--°C"
    property var hourly: []

    function reload(): void {
        const url = "https://api.open-meteo.com/v1/forecast"
            + "?latitude=" + Config.weather.latitude
            + "&longitude=" + Config.weather.longitude
            + "&current=temperature_2m,apparent_temperature,is_day,weather_code"
            + "&hourly=weather_code,temperature_2m,precipitation_probability"
            + "&daily=sunrise,sunset,temperature_2m_max,temperature_2m_min"
            + "&timezone=auto&forecast_days=2";
        const xhr = new XMLHttpRequest();
        xhr.open("GET", url);
        xhr.onreadystatechange = () => {
            if (xhr.readyState !== XMLHttpRequest.DONE || xhr.status !== 200)
                return;
            const json = JSON.parse(xhr.responseText);
            const info = root.getWeatherInfo(json.current.weather_code, json.current.is_day === 1);
            root.icon = info.icon;
            root.description = info.text;
            root.temp = Math.round(json.current.temperature_2m) + "°C";
            root.sunrise = json.daily.sunrise[0].split("T")[1];
            root.sunset = json.daily.sunset[0].split("T")[1];
            root.feelsLike = Math.round(json.current.apparent_temperature) + "°C";
            root.high = Math.round(json.daily.temperature_2m_max[0]) + "°C";
            root.low = Math.round(json.daily.temperature_2m_min[0]) + "°C";

            // Six hours, starting with the current one.
            const start = json.hourly.time.findIndex(t => new Date(t).getTime() > Date.now() - 3600000);
            root.hourly = json.hourly.time.slice(start, start + 6).map((t, i) => ({
                hour: i === 0 ? "Jetzt" : t.split("T")[1],
                temp: Math.round(json.hourly.temperature_2m[start + i]),
                rain: json.hourly.precipitation_probability[start + i] ?? 0,
                icon: root.getWeatherInfo(json.hourly.weather_code[start + i], true).icon
            }));
            root.loaded = true;
        };
        xhr.send();
    }

    // Retries every minute until the first success (network may be late at login).
    Timer {
        interval: root.loaded ? 1800000 : 60000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: root.reload()
    }

    function getWeatherInfo(code, isDay) {
        var c = String(code);
        switch(c) {
            case "0": return { icon: isDay ? "󰖙" : "󰖔", text: "Klar" };
            case "1": return { icon: isDay ? "󰖕" : "󰼱", text: "Überwiegend klar" };
            case "2": return { icon: "󰖐", text: "Teilweise bewölkt" };
            case "3": return { icon: "󰅟", text: "Bedeckt" };
            case "45":
            case "48": return { icon: "󰖑", text: "Nebel" };
            case "51":
            case "53":
            case "55": return { icon: "󰖗", text: "Sprühregen" };
            case "56":
            case "57": return { icon: "󰙿", text: "Gefrierender Sprühregen" };
            case "61": return { icon: "󰖖", text: "Leichter Regen" };
            case "63": return { icon: "󰖖", text: "Regen" };
            case "65": return { icon: "󰖖", text: "Starker Regen" };
            case "66":
            case "67": return { icon: "󰙿", text: "Gefrierender Regen" };
            case "71": return { icon: "󰼶", text: "Leichter Schneefall" };
            case "73": return { icon: "󰼶", text: "Schneefall" };
            case "75": return { icon: "󰼶", text: "Starker Schneefall" };
            case "77": return { icon: "󰼶", text: "Schneegriesel" };
            case "80":
            case "81":
            case "82": return { icon: "󰖖", text: "Regenschauer" };
            case "85":
            case "86": return { icon: "󰼶", text: "Schneeschauer" };
            case "95": return { icon: "󰙾", text: "Gewitter" };
            case "96":
            case "99": return { icon: "󰙾", text: "Gewitter mit Hagel" };
            default:   return { icon: "󰖐", text: "Unbekannt" };
        }
    }
}
