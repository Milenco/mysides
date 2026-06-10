# Makefile for myside related tasks
# User configurable variables below

INSTALL_PATH="/usr/local/bin"
PKGTITLE="mysides"
PKGVERSION=1.0.2
PKGID=com.github.mosen.mysides	

# Architecture settings for macOS 10.15+ compatibility
# Supports both Intel (x86_64) and Apple Silicon (arm64)
ARCHS ?= "x86_64 arm64"
SDKROOT ?= macosx
MACOSX_DEPLOYMENT_TARGET ?= 10.15

#################################################

##Help - Show this help menu
help: 
	@fgrep -h "##" $(MAKEFILE_LIST) | fgrep -v fgrep | sed -e 's/\\$$//' | sed -e 's/##//'

##  build - Create the `mysides` executable using xcode for macOS 10.15+ (Intel & Apple Silicon)
build: clean 
	xcodebuild -configuration Release ARCHS="$(ARCHS)" MACOSX_DEPLOYMENT_TARGET=$(MACOSX_DEPLOYMENT_TARGET) SDKROOT=$(SDKROOT) ONLY_ACTIVE_ARCH=NO

##  build-intel - Build for Intel only (x86_64)
build-intel: clean
	xcodebuild -configuration Release ARCHS="x86_64" MACOSX_DEPLOYMENT_TARGET=$(MACOSX_DEPLOYMENT_TARGET) SDKROOT=$(SDKROOT) ONLY_ACTIVE_ARCH=NO

##  build-arm64 - Build for Apple Silicon only (arm64)
build-arm64: clean
	xcodebuild -configuration Release ARCHS="arm64" MACOSX_DEPLOYMENT_TARGET=$(MACOSX_DEPLOYMENT_TARGET) SDKROOT=$(SDKROOT) ONLY_ACTIVE_ARCH=NO

##  clean - Clean up temporary working directories
clean:
	rm -rf build
	rm -rf pkgroot
	rm -rf out

##  pkg - Create a package using pkgbuild
pkg: build
	mkdir -p pkgroot/${INSTALL_PATH}
	mkdir -p out
	cp -R ./build/Release/mysides pkgroot/${INSTALL_PATH}/
	pkgbuild --root pkgroot --identifier ${PKGID} --version ${PKGVERSION} ${SIGN} --ownership recommended out/${PKGTITLE}-${PKGVERSION}.pkg

##  dmg - Wrap the package inside a dmg
dmg: pkg
	rm -f ./mysides*.dmg
	rm -rf /tmp/mysides-build
	mkdir -p /tmp/mysides-build/
	cp ./Readme.md /tmp/mysides-build
	cp -R ./out/${PKGTITLE}-${PKGVERSION}.pkg /tmp/mysides-build
	hdiutil create -srcfolder /tmp/mysides-build -volname "mysides" -format UDZO -o mysides-${PKGVERSION}.dmg
	rm -rf /tmp/mysides-build

##  universal - Build universal binary (x86_64 + arm64)
universal: clean
	# Build for both architectures
	xcodebuild -configuration Release ARCHS="x86_64 arm64" MACOSX_DEPLOYMENT_TARGET=$(MACOSX_DEPLOYMENT_TARGET) SDKROOT=$(SDKROOT) ONLY_ACTIVE_ARCH=NO
	# Create universal binary using lipo
	mkdir -p build/Release
	lipo -create -output build/Release/mysides build/Release/mysides-x86_64 build/Release/mysides-arm64
