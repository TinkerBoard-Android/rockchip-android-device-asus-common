#
# Copyright 2022 ASUS Limited
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#

PRODUCT_PACKAGES += \
    CarrierDefaultApp \
    CarrierConfig \
    rild \
    libril \
    libreference-ril \
    radio_dependencies \
    dhcpcd \
    libhidlbase.vendor \
    libhwbinder.vendor \
    android.hardware.radio@1.0 \
    android.hardware.radio@1.1 \
    android.hardware.radio@1.2 \
    android.hardware.radio@1.3 \
    android.hardware.radio@1.4 \
    android.hardware.radio@1.5 \
    android.hardware.radio.config@1.0-service \
    android.hardware.radio.config@1.0 \
    android.hardware.radio.config@1.1 \
    android.hardware.radio.config@1.2 \
    android.hardware.radio.config@1.3 \
    android.hardware.radio.deprecated@1.0 \
    android.hardware.secure_element@1.0 \
    android.hardware.secure_element@1.1 \
    android.hardware.secure_element@1.2


PRODUCT_PACKAGES += \
    android.hardware.radio.config-V1-ndk \
    android.hardware.radio-V1-ndk \
    android.hardware.radio.data-V1-ndk \
    android.hardware.radio.messaging-V1-ndk \
    android.hardware.radio.modem-V1-ndk \
    android.hardware.radio.network-V1-ndk \
    android.hardware.radio.sim-V1-ndk \
    android.hardware.radio.voice-V1-ndk

PRODUCT_PROPERTY_OVERRIDES += \
    ro.boot.noril=false \
    ro.radio.noril=false \
    ro.telephony.default_network=26 \
    persist.vendor.radio.apm_sim_not_pwdn=1 \
    persist.vendor.radio.sib16_support=1 \
    persist.vendor.radio.custom_ecc=1 \
    rild.libpath=/vendor/lib64/hw/libreference-ril.so \
    vendor.rild.libpath=/vendor/lib64/hw/libreference-ril.so \
    vendor.rild.libargs=-d/dev/ttyUSB2 \
    persist.vendor.radio.procedure_bytes=SKIP \
    persist.radio.multisim.config=ssss \
    persist.vendor.radio.rat_on=combine

PRODUCT_VENDOR_PROPERTIES += ro.vendor.rilver.release=14

# The system image (Android 16) reads vendor feature flags from /vendor/etc/permissions.
# Without FEATURE_TELEPHONY, PhoneGlobals.onCreate() returns early and the phone/isub
# services are never registered, so no data call is ever requested. This file declares
# telephony, radio.access, subscription, gsm, calling, data and messaging.
PRODUCT_COPY_FILES += \
    frameworks/native/data/etc/android.hardware.telephony.gsm.xml:$(TARGET_COPY_OUT_VENDOR)/etc/permissions/android.hardware.telephony.gsm.xml

# libreference-ril.so reads the Android version to pick a RIL version and aborts
# (strchr()==NULL -> memcpy overflow) on a major version without ".", such as the
# framework's "16". The blob was patched to read ro.vendor.rilver.release instead of
# ro.build.version.release; keep it at the Android release the blob was validated on.
PRODUCT_COPY_FILES += \
    device/asus/common/cellular/libreference-ril.so:$(TARGET_COPY_OUT_VENDOR)/lib64/hw/libreference-ril.so \
    device/asus/common/cellular/libril.so:$(TARGET_COPY_OUT_VENDOR)/lib64/libril.so \
    device/asus/common/cellular/ql-ril.conf:$(TARGET_COPY_OUT_VENDOR)/etc/ql-ril.conf \
    device/asus/common/cellular/chat:/system/bin/chat \
    device/asus/common/cellular/ip-down:/system/etc/ppp/ip-down \
    device/asus/common/cellular/ip-up:/system/etc/ppp/ip-up \
    device/asus/common/cellular/dhcpcd:$(TARGET_COPY_OUT_VENDOR)/bin/dhcpcd

DEVICE_MATRIX_FILE += \
    device/asus/common/cellular/radio_compatibility_matrix.xml
DEVICE_MANIFEST_FILE += \
    device/asus/common/cellular/radio_manifest.xml

BOARD_SEPOLICY_DIRS += \
    device/asus/common/sepolicy/cellular

# The modem is optional: detect it at boot and publish vendor.modem.present so that the
# Android 16 telephony stack does not wait for radio HALs that will never register.
PRODUCT_COPY_FILES += \
    device/asus/common/cellular/modem_detect.sh:$(TARGET_COPY_OUT_VENDOR)/bin/modem_detect.sh \
    device/asus/common/cellular/modem_detect.rc:$(TARGET_COPY_OUT_VENDOR)/etc/init/modem_detect.rc

# Get the long list of APNs
PRODUCT_COPY_FILES += vendor/rockchip/common/phone/etc/apns-full-conf.xml:system/etc/apns-conf.xml
PRODUCT_COPY_FILES += vendor/rockchip/common/phone/etc/spn-conf.xml:system/etc/spn-conf.xml
