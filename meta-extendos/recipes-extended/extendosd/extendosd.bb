SUMMARY = "ExtendOS app"
DESCRIPTION = "The ExtendOS native app."
LICENSE = "CLOSED"

EXTENDOSD_LOCAL ?= "${@ '1' if d.getVar('EXTENDOSD_LOCAL_PATH') else '0' }"

SRC_URI = " \
    ${@'file://' + d.getVar('EXTENDOSD_LOCAL_PATH') if d.getVar('EXTENDOSD_LOCAL_PATH') else 'git://github.com/ansi-sudo/extendosd.git;protocol=https;branch=main'} \
    file://extendosd.service \
"
SRCREV = "${@oe.utils.conditional('EXTENDOSD_LOCAL', '1', '', 'e2824f5b99481f9b5167299ab250f5815dc78e85', d)}"

include ${@'extendosd-crates.inc' if not d.getVar('EXTENDOSD_LOCAL_PATH') else 'extendosd-local-none.inc'}

inherit ${@oe.utils.conditional('EXTENDOSD_LOCAL', '1', 'systemd', 'cargo cargo-update-recipe-crates systemd', d)}

SYSTEMD_SERVICE:${PN} = "extendosd.service"
SYSTEMD_AUTO_ENABLE = "enable"

python () {
    if d.getVar('EXTENDOSD_LOCAL_PATH'):
        d.setVarFlag('do_compile', 'noexec', '1')
}

do_install() {
    if [ "${EXTENDOSD_LOCAL}" = "1" ]; then
        install -d ${D}${bindir}
        install -m 0755 ${UNPACKDIR}/$(basename ${EXTENDOSD_LOCAL_PATH}) ${D}${bindir}/extendosd
    fi
}

do_install:append() {
    install -d ${D}${systemd_system_unitdir}
    install -m 0644 ${UNPACKDIR}/extendosd.service ${D}${systemd_system_unitdir}/extendosd.service
}
