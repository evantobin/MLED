cmake_minimum_required(VERSION 3.5)
if (IDF_TARGET STREQUAL "esp32c6")
    SET(device_type esp32c6_devkit_c)
elseif (IDF_TARGET STREQUAL "esp32")
    SET(device_type esp32_devkit_c)
elseif (IDF_TARGET STREQUAL "esp32c3")
    SET(device_type esp32c3_devkit_m)
elseif (IDF_TARGET STREQUAL "esp32s3")
    SET(device_type esp32s3_devkit_c)
else()
    message(FATAL_ERROR "Unsupported IDF_TARGET '${IDF_TARGET}'. MLED currently supports esp32, esp32c3, esp32c6, and esp32s3.")
endif()
SET(led_type        none)
SET(button_type     iot)

# Only include button driver - MLED has its own LED driver in app_driver.cpp
# This avoids the led_strip ^1.0.0 dependency from esp-matter's led_driver
SET(extra_components_dirs_append "$ENV{ESP_MATTER_PATH}/device_hal/button_driver/iot_button")
