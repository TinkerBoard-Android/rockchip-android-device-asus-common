#!/bin/bash
usage()
{
   echo "USAGE: [-U] [-CK] [-A] [-p] [-o] [-u] [-v VERSION_NAME] [-n BUILD_NUMBER]"
    echo "No ARGS means use default build option                  "
    echo "WHERE: -U = build uboot                                 "
    echo "       -C = build kernel with Clang                     "
    echo "       -K = build kernel                                "
    echo "       -M = build kernel patched by Magisk              "
    echo "       -A = build android                               "
    echo "       -p = will build packaging in IMAGE      "
    echo "       -o = build OTA package                           "
    echo "       -u = build update.img                            "
    echo "       -v = build android with 'user' or 'userdebug'    "
    echo "       -n = set build number    "
    echo "       -r = pack the release    "
    echo "       -d = huild kernel dts name    "
    echo "       -V = build version    "
    echo "       -J = build jobs    "
    exit 1
}

source build/envsetup.sh >/dev/null
BUILD_UBOOT=false
BUILD_KERNEL_WITH_CLANG=false
BUILD_KERNEL=false
BUILD_KERNEL_PATCHED=false
BUILD_ANDROID=false
BUILD_AB_IMAGE=`get_build_var BOARD_USES_AB_IMAGE`
BUILD_UPDATE_IMG=false
BUILD_OTA=false
BUILD_PACKING=false
BUILD_VARIANT=`get_build_var TARGET_BUILD_VARIANT`
BUILD_GKI=`get_build_var BOARD_BUILD_GKI`
KERNEL_DTS=""
#BUILD_VERSION=""
BUILD_JOBS=16

PACK_RELEASE=false

BUILD_NUMBER="${BUILD_NUMBER:-eng-$USER-$(date +%Y%m%d.%H%M)}"
RELEASE_NAME=${TARGET_PRODUCT#"WW_"}
RELEASE_NAME="$RELEASE_NAME"-Android14-"$BUILD_NUMBER"

# check pass argument
while getopts "UCKMABpouvrn:d:V:J:" arg
do
    case $arg in
        U)
            echo "will build u-boot"
            BUILD_UBOOT=true
            ;;
        C)
            echo "will build kernel with Clang"
            BUILD_KERNEL=true
            BUILD_KERNEL_WITH_CLANG=true
            ;;
        K)
            echo "will build kernel"
            BUILD_KERNEL_WITH_CLANG=true
            BUILD_KERNEL=true
            ;;
        M)
            echo "will build kernel patched by Magisk"
            BUILD_KERNEL_PATCHED=true
            ;;
        A)
            echo "will build android"
            BUILD_ANDROID=true
            ;;
        B)
            echo "will build AB Image"
            BUILD_AB_IMAGE=true
            ;;
        p)
            echo "will build packaging in IMAGE"
            BUILD_PACKING=true
            ;;
        o)
            echo "will build ota package"
            BUILD_OTA=true
            ;;
        u)
            echo "will build update.img"
            BUILD_UPDATE_IMG=true
            ;;
        v)
            #BUILD_VARIANT=$OPTARG
	    BUILD_VARIANT_FLAG=true
            ;;
        n)
            BUILD_NUMBER="$OPTARG"-"$(date  +%Y%m%d)"
            RELEASE_NAME=${TARGET_PRODUCT#"WW_"}
            RELEASE_NAME="$RELEASE_NAME"-Android14-v"$BUILD_NUMBER"
	    ;;
        r)
            echo "will pack the release"
            PACK_RELEASE=true
            ;;
        V)
            BUILD_VERSION=$OPTARG
            ;;
        d)
            KERNEL_DTS=$OPTARG
            ;;
        J)
            BUILD_JOBS=$OPTARG
            ;;
        ?)
            usage ;;
    esac
done

TARGET_PRODUCT=`get_build_var TARGET_PRODUCT`
TARGET_BOARD_PLATFORM=`get_build_var TARGET_BOARD_PLATFORM`
TARGET_PRODUCT_MODEL=`get_build_var PRODUCT_MODEL`

if [ "$BUILD_VARIANT_FLAG" = true ] ; then
echo "create image include $BUILD_VARIANT flag"
RELEASE_NAME="$RELEASE_NAME"-"$BUILD_VARIANT"
fi

#set jdk version
export JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
export PATH=$JAVA_HOME/bin:$PATH
export PATH=$ANDROID_BUILD_TOP/prebuilts/clang/host/linux-x86/clang-r487747c/bin:$PATH
export CLASSPATH=.:$JAVA_HOME/lib:$JAVA_HOME/lib/tools.jar

# source environment and chose target product
#BUILD_NUMBER=`get_build_var BUILD_NUMBER`
BUILD_ID=`get_build_var BUILD_ID`
# only save the version code
SDK_VERSION=`get_build_var CURRENT_SDK_VERSION`
UBOOT_DEFCONFIG=`get_build_var PRODUCT_UBOOT_CONFIG`
KERNEL_VERSION=`get_build_var PRODUCT_KERNEL_VERSION`
KERNEL_ARCH=`get_build_var PRODUCT_KERNEL_ARCH`
KERNEL_DEFCONFIG=`get_build_var PRODUCT_KERNEL_CONFIG`
if [ "$KERNEL_DTS" = "" ] ; then
KERNEL_DTS=`get_build_var PRODUCT_KERNEL_DTS`
fi
LOCAL_KERNEL_PATH=kernel-$KERNEL_VERSION
echo "-------------------KERNEL_VERSION:$KERNEL_VERSION"
echo "-------------------KERNEL_DTS:$KERNEL_DTS"

PACK_TOOL_DIR=RKTools/linux/Linux_Pack_Firmware
PROGRAM_IMAGE_TOOLS="../../RKTools/linux/programming_image_tool/programmer_image_tool_v1.2_linux/programmer_image_tool"
IMAGE_PATH=rockdev/Image-$TARGET_PRODUCT
export PROJECT_TOP=`gettop`

#lunch $TARGET_PRODUCT-$BUILD_VARIANT

#DATE=$(date  +%Y%m%d.%H%M)
#STUB_PATH=Image/"$TARGET_PRODUCT"_"$BUILD_VARIANT"_"$KERNEL_DTS"_"$BUILD_VERSION"_"$DATE"
#STUB_PATH="$(echo $STUB_PATH | tr '[:lower:]' '[:upper:]')"
STUB_PATH=IMAGE/"$RELEASE_NAME"
export STUB_PATH=$PROJECT_TOP/$STUB_PATH
export STUB_PATCH_PATH=$STUB_PATH/PATCHES

# build uboot
if [ "$BUILD_UBOOT" = true ] ; then
echo "start build uboot: $UBOOT_DEFCONFIG"
cd u-boot && make clean &&  make mrproper &&  make distclean && make $UBOOT_DEFCONFIG && ./make.sh && cd -
if [ $? -eq 0 ]; then
    echo "Build uboot ok!"
else
    echo "Build uboot failed!"
    exit 1
fi
fi

if [ "$BUILD_KERNEL_WITH_CLANG" = true ] ; then
if [ "$KERNEL_ARCH" = "arm64" ]; then
    ADDON_ARGS="CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1"
else
    ADDON_ARGS="CC=clang LD=ld.lld"
fi
fi
# build kernel
if [ "$BUILD_KERNEL" = true ] ; then
echo "Start build kernel"
cd $LOCAL_KERNEL_PATH && make clean && make $ADDON_ARGS ARCH=$KERNEL_ARCH $KERNEL_DEFCONFIG && make $ADDON_ARGS ARCH=$KERNEL_ARCH $KERNEL_DTS.img -j$BUILD_JOBS && cd -
if [ $? -eq 0 ]; then
    echo "Build kernel ok!"
else
    echo "Build kernel failed!"
    exit 1
fi
if [ "$BUILD_GKI" = true ] ; then
	cd mkcombinedroot && ./copy_moduls.sh && cd -
	if [ $? -eq 0 ]; then
    		echo "copy kernel modules succeed!"
	else
    		echo "copy kernel modules failed!"
    		exit 1
	fi
fi
# build exteranl wifi driver
LOCAL_EXT_WIFI_DRIVER_PATH=external/wifi_driver
LOCAL_WIFI_DRIVER_PATH=$LOCAL_KERNEL_PATH/drivers/net/wireless/rockchip_wlan
if [ -d $LOCAL_EXT_WIFI_DRIVER_PATH ]; then
source $LOCAL_EXT_WIFI_DRIVER_PATH/set_android_version.sh $LOCAL_EXT_WIFI_DRIVER_PATH
echo "Start build exteranl wifi driver"
cd $LOCAL_EXT_WIFI_DRIVER_PATH && make $ADDON_ARGS ARCH=$KERNEL_ARCH -C ../../$LOCAL_KERNEL_PATH M=$PWD clean && cd -
cd $LOCAL_EXT_WIFI_DRIVER_PATH && make $ADDON_ARGS ARCH=$KERNEL_ARCH -C ../../$LOCAL_KERNEL_PATH M=$PWD -j$BUILD_JOBS && cd -
find $LOCAL_EXT_WIFI_DRIVER_PATH -name "*.ko" > $LOCAL_EXT_WIFI_DRIVER_PATH/wifi.load
find $LOCAL_WIFI_DRIVER_PATH -name "*.ko" >> $LOCAL_EXT_WIFI_DRIVER_PATH/wifi.load
if [ $? -eq 0 ]; then
    echo "Build exteranl wifi driver ok!"
else
    echo "Build exteranl wifi driver failed!"
    exit 1
fi
fi

# build rvcam driver
LOCAL_EXT_RVCAM_DRIVER_PATH=$PROJECT_TOP/hardware/rockchip/rvcam/drivers
if [ -d $LOCAL_EXT_RVCAM_DRIVER_PATH ]; then
echo "Start build exteranl rvcam driver"
cd $LOCAL_EXT_RVCAM_DRIVER_PATH && make $ADDON_ARGS ARCH=$KERNEL_ARCH -C $PROJECT_TOP/$LOCAL_KERNEL_PATH M=$PWD clean && cd -
cd $LOCAL_EXT_RVCAM_DRIVER_PATH && make $ADDON_ARGS ARCH=$KERNEL_ARCH -C $PROJECT_TOP/$LOCAL_KERNEL_PATH M=$PWD modules -j$BUILD_JOBS && cd -
if [ $? -eq 0 ]; then
    mkdir -p $LOCAL_EXT_RVCAM_DRIVER_PATH/prebuilts/$KERNEL_VERSION
    find $LOCAL_EXT_RVCAM_DRIVER_PATH -type f -not -path "$LOCAL_EXT_RVCAM_DRIVER_PATH/prebuilts/*" -name "*.ko" | xargs -i cp -rf {} $LOCAL_EXT_RVCAM_DRIVER_PATH/prebuilts/$KERNEL_VERSION/
    echo "Build exteranl rvcam driver ok!"
else
    echo "Build exteranl rvcam driver failed!"
    # exit 1
fi
fi

if [ "$KERNEL_ARCH" = "arm64" ]; then
    KERNEL_DEBUG=$LOCAL_KERNEL_PATH/arch/arm64/boot/Image
else
    KERNEL_DEBUG=$LOCAL_KERNEL_PATH/arch/arm/boot/zImage
fi
cp -rf $KERNEL_DEBUG $OUT/kernel
fi

echo "package resoure.img with charger images"
cd u-boot && ./scripts/pack_resource.sh ../$LOCAL_KERNEL_PATH/resource.img && cp resource.img ../$LOCAL_KERNEL_PATH/resource.img && cd -

IS_VEHICLE=`get_build_var BOARD_ROCKCHIP_VEHICLE`
LOGO_VEHICLE_PATH=`get_build_var TARGET_DEVICE_DIR`
if [ "$IS_VEHICLE" = true ]; then
./$LOGO_VEHICLE_PATH/pack_resource.sh ./$LOCAL_KERNEL_PATH/resource.img && cp resource.img ./$LOCAL_KERNEL_PATH/resource.img
fi

# Limit all sub-make jobs to BUILD_JOBS to prevent memory overuse
export MAKEFLAGS="-j$BUILD_JOBS"

# build android
if [ "$BUILD_ANDROID" = true ] ; then
    echo BUILD_NUMBER=$BUILD_NUMBER
    echo ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER
    echo ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
    # build OTA
    if [ "$BUILD_OTA" = true ] ; then
        INTERNAL_OTA_PACKAGE_OBJ_TARGET=obj/PACKAGING/target_files_intermediates/$TARGET_PRODUCT-target_files-*.zip
        INTERNAL_OTA_PACKAGE_TARGET=$TARGET_PRODUCT-ota-*.zip

	if [ -e out/dist ]; then
            rm -rf out/dist
        fi

        if [ "$BUILD_AB_IMAGE" = true ] ; then
            echo "make ab image and generate ota package"
            echo "BUILD_JOBS=$BUILD_JOBS"
            #make installclean
            #make BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION -j$BUILD_JOBS
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS installclean
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi

            #make dist -j$BUILD_JOBS BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS dist BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi
            ./mkimage_ab.sh ota
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi
        else
            echo "generate ota package"
            #make installclean
            #make BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION -j$BUILD_JOBS
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS installclean
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi
            #make dist -j$BUILD_JOBS BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS dist BUILD_NUMBER=$BUILD_NUMBER ASUS_CSC_BUILD_NUMBER=$ASUS_CSC_BUILD_NUMBER ASUS_PROJECT_VERSION=$ASUS_PROJECT_VERSION
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi
            ./mkimage.sh ota
            # check the result of make
            if [ $? -eq 0 ]; then
                echo "Build android ok!"
            else
                echo "Build android failed!"
                exit 1
            fi
        fi
        cp $OUT/$INTERNAL_OTA_PACKAGE_TARGET $IMAGE_PATH/
        cp $OUT/$INTERNAL_OTA_PACKAGE_OBJ_TARGET $IMAGE_PATH/
    else # regular build without OTA
        echo "start build android"
        echo "BUILD_JOBS=$BUILD_JOBS"
        #make installclean
        #make BUILD_NUMBER=$BUILD_NUMBER -j$BUILD_JOBS
        build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS installclean
        build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS BUILD_NUMBER=$BUILD_NUMBER
        # check the result of make
        if [ $? -eq 0 ]; then
            echo "Build android ok!"
        else
            echo "Build android failed!"
            exit 1
        fi
        build/soong/soong_ui.bash --make-mode -j$BUILD_JOBS dist BUILD_NUMBER=$BUILD_NUMBER
        if [ $? -eq 0 ]; then
            echo "Build android dist ok!"
        else
            echo "Build android dist failed!"
            exit 1
        fi
    fi
else # repack boot
    make bootimage
    make bootimage_debug
fi

if [ "$BUILD_OTA" != true ] ; then
	# mkimage.sh
	echo "make and copy android images"
	./mkimage.sh
	if [ $? -eq 0 ]; then
		echo "Make image ok!"
	else
		echo "Make image failed!"
		exit 1
	fi
fi

if [ "$BUILD_KERNEL_PATCHED" = true ] ; then
    echo "Start build kernel patched by Magisk"

    if [[ $TARGET_PRODUCT = "Sanden_VM" ]] || [[ $TARGET_PRODUCT = "Sanden_CM" ]] ; then
        echo "For $TARGET_PRODUCT"
        echo "replace path $IMAGE_PATH"
        cp device/asus/tinker_board_3/$TARGET_PRODUCT/prebuild/apps/Magisk/boot_patched.img $IMAGE_PATH/boot.img
        elif [ $TARGET_PRODUCT = "Tinker_Board_2" ] ; then
                cp device/asus/tinker_board_2/Prebuilts/apps/Magisk/boot_patched.img $IMAGE_PATH/boot.img
    else
        echo "No support the PRODUCT $TARGET_PRODUCT"
    fi
fi

if [ "$BUILD_UPDATE_IMG" = true ] ; then
    mkdir -p $PACK_TOOL_DIR/rockdev/Image/
    cp -f $IMAGE_PATH/* $PACK_TOOL_DIR/rockdev/Image/

    echo "Make update.img"
    if [[ $TARGET_PRODUCT =~ "PX30" ]]; then
	cd $PACK_TOOL_DIR/rockdev && ./mkupdate.sh px30 Image
    elif [[ $TARGET_PRODUCT =~ "rk356x_box" ]]; then
	if [ "$BUILD_AB_IMAGE" = true ] ; then
		cd $PACK_TOOL_DIR/rockdev && ./mkupdate_ab_$TARGET_PRODUCT.sh
	else
		cd $PACK_TOOL_DIR/rockdev && ./mkupdate_$TARGET_PRODUCT.sh
	fi
    else
		cd $PACK_TOOL_DIR/rockdev && ./mkupdate.sh $TARGET_BOARD_PLATFORM Image
    fi

    if [ $? -eq 0 ]; then
        echo "Make update image ok!"
    else
        echo "Make update image failed!"
        exit 1
    fi
    cd -
    mv $PACK_TOOL_DIR/rockdev/update.img $IMAGE_PATH/ -f
    rm $PACK_TOOL_DIR/rockdev/Image -rf

    if [[ $TARGET_PRODUCT = "Tinker_Board_3" ]] || [[ $TARGET_PRODUCT = "Tinker_Board_3N" ]] || [[ $TARGET_PRODUCT = "Sanden_VM" ]] || [[ $TARGET_PRODUCT = "Sanden_CM" ]] || [[ $TARGET_PRODUCT = "Tinker_Board_3_RV" ]]; then
        echo "EMMC or SD card full image..."
        cd $IMAGE_PATH/
        echo $IMAGE_PATH
        $PROGRAM_IMAGE_TOOLS -i update.img -t emmc
        mv out_image.img $TARGET_PRODUCT-raw.img
        cd -
    else
        cd device/asus/common
        TARGET_PRODUCT=$TARGET_PRODUCT ./sdboot.sh
        cd -
    fi
fi

if [ "$BUILD_PACKING" = true ] ; then
echo "make and copy packaging in IMAGE "

mkdir -p $STUB_PATH
mkdir -p $STUB_PATH/IMAGES/
cp $IMAGE_PATH/* $STUB_PATH/IMAGES/

if [ "$PACK_RELEASE" = true ] ; then
    mv $STUB_PATH/IMAGES/$TARGET_PRODUCT-raw.img $STUB_PATH/$RELEASE_NAME.img
    cd $STUB_PATH
    zip -r $RELEASE_NAME.zip $RELEASE_NAME.img
    sha256sum $RELEASE_NAME.zip > $RELEASE_NAME.zip.sha256sum
    rm $RELEASE_NAME.img
    cd -
fi

#Generate patches

.repo/repo/repo forall  -c "$PROJECT_TOP/device/rockchip/common/gen_patches_body.sh"
.repo/repo/repo manifest -r -o out/commit_id.xml
#Copy stubs
cp out/commit_id.xml $STUB_PATH/manifest_$RELEASE_NAME.xml

mkdir -p $STUB_PATCH_PATH/kernel
cp $LOCAL_KERNEL_PATH/.config $STUB_PATCH_PATH/kernel
cp $LOCAL_KERNEL_PATH/vmlinux $STUB_PATCH_PATH/kernel

cp build.sh $STUB_PATH/build.sh
#Save build command info
echo "Build as $LOCAL_KERNEL_PATH"                                                                   >> $STUB_PATH/build_cmd_info.txt
echo "uboot:   ./make.sh $UBOOT_DEFCONFIG"                                                           >> $STUB_PATH/build_cmd_info.txt
echo "kernel:  make ARCH=$KERNEL_ARCH $KERNEL_DEFCONFIG && make ARCH=$KERNEL_ARCH $KERNEL_DTS.img"   >> $STUB_PATH/build_cmd_info.txt
echo "android: lunch $TARGET_PRODUCT-$BUILD_VARIANT && make installclean && make"                    >> $STUB_PATH/build_cmd_info.txt
echo "version: $SDK_VERSION"                                                                         >> $STUB_PATH/build_cmd_info.txt
echo "finger:  $BUILD_ID/$BUILD_NUMBER/$BUILD_VARIANT"                                               >> $STUB_PATH/build_cmd_info.txt
fi
