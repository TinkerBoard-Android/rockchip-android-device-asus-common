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

# Board overlay first: the earlier overlay directory wins when both define the same resource.
# The board .mk files are not loaded by the ssi product, so they are added from here.
ifeq ($(strip $(PRODUCT_ASUS_NAME)),Tinker_Board_3N)
DEVICE_PACKAGE_OVERLAYS += device/asus/tinker_board_3/Tinker_Board_3N/overlay
else ifeq ($(strip $(PRODUCT_ASUS_NAME)),Sanden_CM)
DEVICE_PACKAGE_OVERLAYS += device/asus/tinker_board_3/Sanden_CM/overlay
else ifeq ($(strip $(PRODUCT_ASUS_NAME)),Sanden_VM)
DEVICE_PACKAGE_OVERLAYS += device/asus/tinker_board_3/Sanden_VM/overlay
endif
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
