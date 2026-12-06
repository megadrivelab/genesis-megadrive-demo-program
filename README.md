# Mega Drive Test Program / Тестовая программа для Sega Mega Drive

[English](#english) | [Русский](#русский)

---

## English

A test program for the **Sega Genesis / Mega Drive**, written in 68000 assembly using **[Easy68k v5.16.01](http://www.easy68k.com/)**.  
Created as part of the [Mega Drive Lab](https://youtube.com/@MegaDriveLabEN) YouTube tutorial series.

### What it does
- Displays a space-themed scene (Earth, Moon, starfield) with plane scrolling
- Demonstrates sprites and frame-by-frame animation (meteors)
- Implements a real-time digital clock (`HH:MM:SS`)
- Reads joypad input to control and toggle the clock

### Previous versions
Each release corresponds to a working version from the tutorial videos.  
Click **[Releases](../../releases)** to download and browse older versions.

### Files

| File | Description |
| :--- | :--- |
| `main.x68` | Main program |
| `inc/equates.inc` | Constants and VDP register definitions |
| `inc/macros.asm` | Macro definitions |
| `inc/subroutines.asm` | Subroutines |
| `data/tiledata.asm` | Background tile graphics |
| `data/tiles_meteors.asm` | Meteor sprite tile graphics |
| `data/tiles_clock.asm` | Digital clock sprite tile graphics |
| `data/mapdata.asm` | Tilemap data (Plane A, Plane B, Window) |
| `data/palettedata.asm` | Color palette data |
| `data/sine_lut.asm` | Sine lookup table |
| `rom/rom.bin` | Compiled ROM for emulator |

---

## Русский

Тестовая программа для **Sega Mega Drive**, написанная на ассемблере 68000 в среде **[Easy68k v5.16.01](http://www.easy68k.com/)**.  
Сделана для видео по программированию Sega Mega Drive на моём YouTube-канале [Mega Drive Lab](https://youtube.com/@MegaDriveLab).

### Что делает
- Показывает космическую сцену (Земля, Луна, звёздное небо) со сдвигом плоскостей
- Демонстрирует работу со спрайтами и покадровую анимацию (метеориты)
- Реализует цифровые часы (`ЧЧ:ММ:СС`)
- Считывает нажатия кнопок геймпада для настройки и отображения часов

### Предыдущие версии
Каждый релиз соответствует работающей версии программы из видео.  
Нажмите на кнопочку **[Releases](../../releases)**, чтобы скачать и посмотреть предыдущие версии.

### Файлы

| Файл | Описание |
| :--- | :--- |
| `main.x68` | Основная программа |
| `inc/equates.inc` | Константы и регистры VDP |
| `inc/macros.asm` | Определения макросов |
| `inc/subroutines.asm` | Подпрограммы |
| `data/tiledata.asm` | Фоновая графика (тайлы) |
| `data/tiles_meteors.asm` | Графика спрайтов метеоритов |
| `data/tiles_clock.asm` | Графика спрайтов часов |
| `data/mapdata.asm` | Тайловые карты (Plane A, Plane B, Window) |
| `data/palettedata.asm` | Цветовая палитра |
| `data/sine_lut.asm` | Таблица синусов |
| `rom/rom.bin` | Скомпилированный ROM для эмулятора |
