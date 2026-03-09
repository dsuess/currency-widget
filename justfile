project := "CurrencyWidget.xcodeproj"
app_name := "CurrencyWidget"
config := "Debug"

# List available recipes
default:
    @just --list

# Generate xcodeproj from project.yml
generate:
    xcodegen generate

# Build the app and widget extension
build: generate
    xcodebuild -project {{project}} -scheme {{app_name}} -configuration {{config}} build

# Kill running instances of the app and widget
kill:
    -killall {{app_name}} 2>/dev/null
    -killall RateWidgetExtension 2>/dev/null

# Rebuild: kill running instances, then build fresh
rebuild: kill build

# Clean build artifacts
clean:
    xcodebuild -project {{project}} -scheme {{app_name}} -configuration {{config}} clean
    rm -rf build/
    rm -rf ~/Library/Developer/Xcode/DerivedData/{{app_name}}-*
