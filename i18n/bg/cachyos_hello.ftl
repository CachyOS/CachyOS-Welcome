# Диалог „Относно“
about-dialog-title = CachyOS Hello
about-dialog-comments = Екран за добре дошли за CachyOS

# Страница с оптимизации
tweaks = Оптимизации
fixes = Помощни инструменти
applications = Приложения
removed-db-lock = Заключването на базата данни на Pacman беше премахнато!
lock-doesnt-exist = Заключване на базата данни на Pacman не съществува!
orphans-not-found = Не са намерени сирачни пакети (orphans)!
package-not-installed = Пакетът '{$package_name}' не е инсталиран!
gaming-package-installed = Геймърските пакети вече са инсталирани!
winboat-package-installed = Пакетите на Winboat вече са инсталирани!
vram-management-package-installed = Пакетите за управление на VRAM вече са инсталирани!

# Страница за отстраняване на проблеми
troubleshooting = Отстраняване на проблеми

# Страница с DNS връзки
dns-settings = Настройки на DNS
select-connection = Изберете връзка:
select-dns-server = Изберете DNS сървър:
apply = Приложи
reset = Нулирай
enable-encrypted-dns = Включване на DNS over {$protocol} ({$abbr})
dns-type-label = Тип DNS:
dns-type-tooltip = Изберете как се пренасят DNS заявките. Криптираните типове (DoT/DoH/DoQ) изискват поддръжка от сървъра; DoH и DoQ инсталират и използват локалния прокси blocky.
dns-type-plain = Обикновен (некриптиран)
dns-type-dot = DNS over TLS (DoT)
dns-type-doh = DNS over HTTPS (DoH)
dns-type-doq = DNS over QUIC (DoQ)
blocky-install-failed = Неуспешно инсталиране на blocky за поддръжка на {$mode}!
test-latency = Тествай закъснението на избрания сървър
test-latency-tooltip = Измерете мрежовото закъснение до избрания DNS сървър
best-server = Избери най-добрия сървър по закъснение
best-server-tooltip = Тества основните DNS сървъри (без филтриращите варианти) и избира най-бързия
latency-result = {""}
server-info = {""}
latency-testing = тестване...
latency-timeout = изтекло време
latency-no-result = няма отговор от сървър
custom-dns = Персонален
dhcp-automatic = DHCP (автоматично)
custom-dns-ip = Адреси {$version} (разделени със запетая):
custom-dns-dot-hostname = Име на хост за DoT (по избор):
custom-dns-invalid = Моля, въведете поне един IPv4 или IPv6 адрес
custom-dns-invalid-hostname = Невалидно име на хост за DoT
custom-dns-doh-url = URL за DoH (за DNS over HTTPS):
custom-dns-doh-url-required = Моля, въведете валиден DoH URL, започващ с https://
custom-dns-doq-endpoint = Крайна точка за DoQ (за DNS over QUIC):
custom-dns-doq-endpoint-required = Моля, въведете валидна крайна точка за DoQ, започваща с quic: или quic://
dns-check-hint = След прилагане проверете вашия DNS доставчик на {$dnscheck_url}
dns-server-changed = DNS сървърът е сменен успешно!
dns-server-pending = DNS сървърът е запазен. Прекъснете и възстановете мрежовата връзка (или я изключете/включете), за да влезе промяната в сила.
dns-server-failed = Неуспешно задаване на DNS сървър!
dns-server-reset = DNS сървърът е нулиран!
dns-server-reset-failed = Неуспешно нулиране на DNS сървъра!
winboat-install-failed = Неуспешно инсталиране на Winboat!

# Страница с оптимизации (tweaks)
tweak-enabled-title = {$tweak} е включено
tweak-psd-tooltip = Използва RAM за профилите на браузъра (по-бързо, по-малко износване на диска)
tweak-psd-low-memory-warning = Системата ви има само {$ram} GB RAM. Profile-sync-daemon пази профилите на браузъра в {$path}, което по подразбиране е ограничено до 10% от RAM. Ако се запълни, приложенията може да не стартират. Да се включи ли все пак?
tweak-oomd-tooltip = Активно прекратява процеси при ниска памет, за да предотврати замръзвания
tweak-bpftune-tooltip = Автоматично настройва мрежата на системата
tweak-bluetooth-tooltip = Включва поддръжка на Bluetooth безжични устройства (мишки, аудио и др.)
tweak-ananicycpp-tooltip = Автоматично регулира приоритетите на процесите за по-добра отзивчивост на системата
tweak-cachyupdate-tooltip = Известие за обновления в системната област (tray)

# Страница с оптимизации (помощни инструменти)
remove-lock-title = Премахване на заключването на базата данни
reinstall-title = Преинсталиране на всички пакети
reset-keyrings-title = Нулиране на ключовите пръстени (keyrings)
update-system-title = Обновяване на системата
remove-orphans-title = Премахване на сирачни пакети (orphans)
clear-pkgcache-title = Изчистване на кеша на пакетите
rankmirrors-title = Класиране на огледалните сървъри (mirrors)
dnsserver-title = Смяна на DNS сървър
show-kwinw-debug-title = Показване на debug прозореца на kwin (Wayland)
install-gaming-title = Инсталиране на геймърски пакети
install-winboat-title = Инсталиране на Winboat
install-vram-management-title = Инсталиране на управление на VRAM
install-vram-management-tooltip = Дава приоритет на VRAM за приложението на преден план, така че GPU драйверът да избягва изливане на буфери в системната RAM (GTT).
setup-eac-title = Настройване на Easy Anti-Cheat
setup-eac-tooltip = Настройва Secure Boot и EAC ядрото за игри, които използват Easy Anti-Cheat. Първо поставете фърмуера в Setup Mode, освен ако вече не използвате Secure Boot със sbctl.

# Главна страница (бутони)
button-about-tooltip = Относно
button-web-resource-tooltip = Уеб ресурс
button-development-label = Разработка
button-software-label = Софтуер
button-donate-label = Подкрепи ни
button-forum-label = Форум
button-installer-label = Стартиране на инсталатора
button-involved-label = Включете се
button-readme-label = Прочети ме
button-release-info-label = Информация за версията
button-wiki-label = Уики

# Главна страница (секции)
section-docs = ДОКУМЕНТАЦИЯ
section-installer = ИНСТАЛАЦИЯ
section-support = ПОДДРЪЖКА
section-project = ПРОЕКТ

# Главна страница (стартиране на инсталатора)
calamares-install-type = Тип инсталация на Calamares

# Главна страница (основен текст)
offline-error = Не може да се стартира онлайн инсталация! Няма интернет връзка
unsupported-hw-warning = Опитвате се да инсталирате на хардуер, който не се поддържа от текущото ISO; инсталацията ви няма да има право на поддръжка
desktop-on-handheld-error = Опитвате се да инсталирате издание Desktop на ръчно устройство. Моля, използвайте издание Handheld за правилна поддръжка на този хардуер
outdated-version-warning = Използвате по-стара версия на CachyOS ISO; моля, обмислете използването на най-новата версия за инсталации
testing-iso-warning = Използвате тестово ISO; тестовите ISO не се считат за стабилни и готови за употреба
tweaksbrowser-label = Приложения/Оптимизации
appbrowser-label = Инсталиране на приложения
troubleshooting-label = Отстраняване на проблеми
launch-start-label = Стартиране при стартиране на системата
welcome-title = Добре дошли в CachyOS!
welcome-body =
    Благодарим ви, че се присъединихте към нашата общност!

    Ние, разработчиците на CachyOS, се надяваме, че ще се наслаждавате на използването на CachyOS толкова, колкото ние се наслаждаваме да я създаваме. Връзките по-долу ще ви помогнат да започнете с новата си операционна система. Насладете се на изживяването и не се колебайте да ни изпратите обратна връзка.
