# Гитарный тюнер

Компактный тюнер на Waveshare ESP32-C6-LCD-1.47 с цифровым микрофоном INMP441. В ревизии 05 один модуль Gaqqee TP5400 заряжает защищённый LiPo 1S **1000 мА·ч** и питает контроллер от 5 В.

[![Корпус тюнера](models/v3/images/case.jpg)](models/v3/README.md)

- [Монтаж для телефона](hardware/fritzing/tuner.png) · [Электрическая схема](hardware/fritzing/schematic.png) · [Fritzing](hardware/fritzing/tuner.fzz)
- [Модули, распайка и первый запуск](hardware/README.md)
- [Корпус 03 · 80 × 60 × 23 мм](models/v3/README.md) · [Компоновка](models/v3/images/layout.jpg) · [Порты](models/v3/images/usb.jpg)
- [OpenSCAD](models/v3/tuner.scad) · [3MF](models/v3/tuner.3mf) · [Пробник портов](models/v3/stl/ports.stl) · [Автономная 3D-модель](models/v3/tuner-3D.html)
- [Контекст](docs/context.md) · [План прошивки](firmware/README.md)

**Выключите SW1 до подключения любого USB.** Для зарядки используйте верхний Micro-USB, для прошивки правый USB-C. Подключайте только один кабель. Оставляйте питание выключенным до отключения кабеля.

Это цифровой прототип. До печати проверьте размеры Gaqqee и батареи. До зарядки сверьте ток с паспортом ячейки. На схеме продавца предусмотрено около 1 А, для проекта выбрано около 400 мА. Прошивка, сборка и измерения на реальном устройстве ещё впереди.

[Архив электроники 04](hardware/rev04/README.md) · [Корпус 02](models/v2/README.md) · [Корпус 01](models/README.md)
