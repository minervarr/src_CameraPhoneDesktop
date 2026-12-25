# The UI faces PhoneCam ships — one allowlist for desktop and Android.
#
# The `assets/fonts` submodule is ~127 MB and contains families this app never
# opens. Both the desktop build and the APK copy only what the code loads.
#
# Paths are relative to assets/fonts/. They must match the names the app opens
# through Host::dataReader() at runtime (desktop: <exe>/fonts/...; Android:
# APK asset `fonts/...`). If you add a face to the UI, add it here in the same
# change; a missing face degrades to a blank glyph, not a build error.
#
# New Computer Modern is OFL-1.1 / GPL-3.0 per the submodule's README. Include
# the license text in the shipped artifact. See docs/decisions/0006-licensing.md.

set(PHONECAM_SHIPPED_FONTS
    newcomputermodern/NewCM10-Regular.otf
    newcomputermodern/NewCM10-Bold.otf
    newcomputermodern/NewCM10-Italic.otf
    newcomputermodern/NewCMMono10-Regular.otf)

# Copy the allowlist into <dest>. Call it on the target that ships, after the
# target exists. `dest` may be a generator expression (e.g.
# $<TARGET_FILE_DIR:phonecam-desktop>/fonts); CMake evaluates it at build time.
function(phonecam_copy_fonts target repo_root dest)
    add_custom_command(TARGET ${target} POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E make_directory ${dest}
        COMMENT "Copying PhoneCam fonts to ${dest}")
    foreach(f ${PHONECAM_SHIPPED_FONTS})
        add_custom_command(TARGET ${target} POST_BUILD
            COMMAND ${CMAKE_COMMAND} -E copy_if_different
                ${repo_root}/assets/fonts/${f} ${dest}/${f})
    endforeach()
endfunction()
