about-dialog-title = CachyOS Hello
about-dialog-comments = CachyOS-i tervituskuva

# Tweaks page
tweaks = Kohandused
fixes = Utiliidid
applications = Rakendused
removed-db-lock = Pacmani andmebaasi lukk on eemaldatud!
lock-doesnt-exist = Pacmani andmebaasi lukku ei eksisteeri!
orphans-not-found = Ühtegi orbpaketti ei leitud!
package-not-installed = Paketti '{$package_name}' pole paigaldatud!
gaming-package-installed = Mängupaketid on juba paigaldatud!


# Dns Connections page
dns-settings = DNS-i seaded
select-connection = Vali ühendus:
select-dns-server = Vali DNS-server:
apply = Rakenda
reset = Lähtesta
enable-encrypted-dns = Luba DNS üle {$protocol} ({$abbr})
test-latency = Testi valitud serveri viivitust
test-latency-tooltip = Mõõda võrgu viivitust valitud DNS-serverini
best-server = Vali parim server viivituse järgi
best-server-tooltip = Testi põhi-DNS-servereid (ilma filtreerimisvariantideta) ja vali kiireim
latency-result = {""}
server-info = {""}
latency-testing = testimine...
latency-timeout = ajalõpp
latency-no-result = ükski server ei vastanud
dns-check-hint = Pärast rakendamist kontrolli oma DNS-teenusepakkujat aadressil {$dnscheck_url}
dns-server-changed = DNS-server on edukalt muudetud!
dns-server-failed = DNS-serveri seadistamine ebaõnnestus!
dns-server-reset = DNS-server on lähtestatud!
dns-server-reset-failed = DNS-serveri lähtestamine ebaõnnestus!

# Tweaks page (tweaks)
tweak-enabled-title = {$tweak} on lubatud
tweak-psd-tooltip = Kasuta brauseri profiilide jaoks RAM-i (kiirem, vähem kettakulumist)
tweak-oomd-tooltip = Sulge ennetavalt protsesse mälu vähesuse korral, et vältida hangumisi
tweak-bpftune-tooltip = Häälesta automaatselt süsteemi võrku
tweak-bluetooth-tooltip = Luba Bluetoothi tugi juhtmevabadele seadmetele (hiired, heli jne)
tweak-ananicycpp-tooltip = Reguleeri automaatselt protsesside prioriteete parema süsteemi reageerimisvõime jaoks

# Tweaks page (fixes)
remove-lock-title = Eemalda andmebaasi lukk
reinstall-title = Paigalda uuesti kõik paketid
reset-keyrings-title = Lähtesta võtmehoidjad
update-system-title = Süsteemi uuendus
remove-orphans-title = Eemalda orbpaketid
clear-pkgcache-title = Tühjenda pakettide vahemälu
rankmirrors-title = Järjesta peeglid
dnsserver-title = Muuda DNS-serverit
show-kwinw-debug-title = Näita kwin(Wayland) silumisakent
install-gaming-title = Paigalda mängupaketid

# Main Page (buttons)
button-about-tooltip = Teave
button-web-resource-tooltip = Veebiressurss
button-development-label = Arendus
button-software-label = Tarkvara
button-donate-label = Anneta
button-forum-label = Foorum
button-installer-label = Käivita paigaldaja
button-involved-label = Osale
button-readme-label = Loe mind
button-release-info-label = Väljalaske info
button-wiki-label = Viki

# Main Page (sections)
section-docs = DOKUMENTATSIOON
section-installer = PAIGALDUS
section-support = TUGI
section-project = PROJEKT

# Main Page (launch installer)
calamares-install-type = Calamares'i paigalduse tüüp

# Main Page (body)
offline-error = Võrgupaigaldust ei saa alustada! Internetiühendus puudub
unsupported-hw-warning = Proovite paigaldada riistvarale, mida praegune ISO ei toeta, teie paigaldus ei kuulu toe alla
desktop-on-handheld-error = Proovite paigaldada töölaua väljaannet pihuseadmele. Palun kasutage selle riistvara nõuetekohaseks toeks väljaannet Handheld
outdated-version-warning = Kasutate CachyOS ISO vanemat versiooni, palun kaaluge paigaldamiseks uusima versiooni kasutamist
testing-iso-warning = Kasutate testimiseks mõeldud ISO-d, testimis-ISO-sid ei peeta stabiilseteks ja kasutusvalmiteks
tweaksbrowser-label = Rakendused/Kohandused
appbrowser-label = Paigalda rakendusi
launch-start-label = Käivita käivitamisel
welcome-title = Tere tulemast CachyOS-i!
welcome-body =
    Täname, et liitusite meie kogukonnaga!

    Meie, CachyOS-i arendajad, loodame, et teile meeldib CachyOS-i kasutamine sama palju kui meile selle ehitamine. Allolevad lingid aitavad teil oma uue operatsioonisüsteemiga alustada. Nii et nautige kogemust ja ärge kartke meile oma tagasisidet saata.

winboat-package-installed = Winboati paketid on juba paigaldatud!
vram-management-package-installed = VRAM-i halduse paketid on juba paigaldatud!
troubleshooting = Tõrkeotsing
dns-type-label = DNS-i tüüp:
dns-type-tooltip = Vali, kuidas DNS-päringuid edastatakse. Krüpteeritud tüübid (DoT [DNS over TLS], DoH [DNS over HTTPS], DoQ [DNS over QUIC]) nõuavad serveri tuge; DoH ja DoQ paigaldavad ja kasutavad blocky kohalikku puhverserverit.
dns-type-plain = Tavaline (krüpteerimata)
dns-type-dot = DNS üle TLS-i (DoT [DNS over TLS])
dns-type-doh = DNS üle HTTPS-i (DoH [DNS over HTTPS])
dns-type-doq = DNS üle QUIC-i (DoQ [DNS over QUIC])
blocky-install-failed = Blocky paigaldamine {$mode} toe jaoks ebaõnnestus!
custom-dns = Kohandatud
dhcp-automatic = DHCP (automaatne)
custom-dns-ip = {$version} aadressid (komadega eraldatud):
custom-dns-dot-hostname = DoT-i hostinimi (valikuline):
custom-dns-invalid = Sisesta vähemalt üks IPv4 või IPv6 aadress
custom-dns-invalid-hostname = Vigane DoT-i hostinimi
custom-dns-doh-url = DoH [DNS over HTTPS] URL (DNS üle HTTPS-i jaoks):
custom-dns-doh-url-required = Sisesta kehtiv DoH URL, mis algab https://
custom-dns-doq-endpoint = DoQ [DNS over QUIC] lõpp-punkt (DNS üle QUIC-i jaoks):
custom-dns-doq-endpoint-required = Sisesta kehtiv DoQ lõpp-punkt, mis algab quic: või quic://
dns-server-pending = DNS-server on salvestatud. Muudatuse jõustumiseks ühenda võrk uuesti (või lülita see välja ja sisse).
winboat-install-failed = Winboati paigaldamine ebaõnnestus!
tweak-psd-low-memory-warning = Sinu süsteemil on ainult {$ram} GB muutmälu. Profile-sync-daemon hoiab brauseriprofiile kaustas {$path}, mis on vaikimisi piiratud 10%-ga muutmälust. Kui see täitub, ei pruugi rakendused käivituda. Kas lubada see ikkagi?
tweak-cachyupdate-tooltip = Uuendusteadete ikoon süsteemisalves
install-winboat-title = Paigalda Winboat
install-vram-management-title = Paigalda VRAM-i haldus
install-vram-management-tooltip = Sea esiplaanil oleva rakenduse VRAM esikohale, et GPU draiver väldiks puhvrite lekkimist süsteemi muutmällu (GTT).
setup-eac-title = Seadista Easy Anti-Cheat
setup-eac-tooltip = Seadista Secure Boot ja EAC tuum mängudele, mis kasutavad Easy Anti-Cheati. Pane püsivara esmalt Setup Mode'i, välja arvatud juhul, kui kasutad juba Secure Booti koos sbctl-iga.
troubleshooting-label = Tõrkeotsing
