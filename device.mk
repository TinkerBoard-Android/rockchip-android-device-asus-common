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
    ASUSToolkit \
    asus-debugger-d \
    klogger \
    tcpdump2 \
    AsusDebugger \
    debugger.conf

DEVICE_PACKAGE_OVERLAYS += device/asus/common/overlay

# The ssi system is built as ssi_16_arm64 and would otherwise win over the vendor/odm values
# (ro.product.model "SSI 16 on ARM64" instead of "Tinker Board 3N"). Prefer vendor/odm.
PRODUCT_SYSTEM_PROPERTIES += \
    ro.product.property_source_order=odm,vendor,product,system_ext,system

#TinkerConfig
PRODUCT_PACKAGES += \
    TinkerConfig

#KioskMode
PRODUCT_PACKAGES += \
    KioskMode
PRODUCT_COPY_FILES += \
    device/asus/common/prebuilts/KioskMode/privapp-permissions-com.asus.tinker_launcher.xml:system/etc/permissions/privapp-permissions-com.asus.tinker_launcher.xml

# Include board-specific device.mk based on PRODUCT_ASUS_NAME (set by vendorsetup.sh)
ifneq ($(strip $(PRODUCT_ASUS_NAME)),)
$(call inherit-product, device/asus/tinker_board_3/device.mk)
endif
