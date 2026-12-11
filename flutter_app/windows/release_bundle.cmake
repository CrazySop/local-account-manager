# Use the target toolchain's redistributable files, never DLLs from System32.
if(MSVC)
  set(CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS_SKIP TRUE)
  set(CMAKE_INSTALL_DEBUG_LIBRARIES FALSE)
  set(CMAKE_INSTALL_DEBUG_LIBRARIES_ONLY FALSE)
  include(InstallRequiredSystemLibraries)
  if(CMAKE_CXX_COMPILER_ARCHITECTURE_ID STREQUAL "x64")
    set(required_crt msvcp140.dll vcruntime140.dll vcruntime140_1.dll)
    foreach(dll IN LISTS CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS)
      get_filename_component(name "${dll}" NAME)
      string(TOLOWER "${name}" name)
      list(REMOVE_ITEM required_crt "${name}")
    endforeach()
    if(required_crt)
      install(CODE "if(CMAKE_INSTALL_CONFIG_NAME MATCHES \"^(Release|Profile)$\")
        message(FATAL_ERROR \"Missing x64 VC++ redistributables: ${required_crt}. Install the matching MSVC Redist build component.\")
      endif()" COMPONENT Runtime)
    endif()
  endif()
  install(FILES ${CMAKE_INSTALL_SYSTEM_RUNTIME_LIBS}
    DESTINATION "${INSTALL_BUNDLE_LIB_DIR}" CONFIGURATIONS Profile Release COMPONENT Runtime)
endif()

set(repo "${CMAKE_CURRENT_LIST_DIR}/../..")
set(ext "${repo}/browser_extension")
install(FILES "${ext}/manifest.json" "${ext}/popup.html" "${ext}/popup.css"
  "${ext}/popup.mjs" "${ext}/protocol.mjs" "${ext}/page.mjs"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}/browser_extension" CONFIGURATIONS Profile Release COMPONENT Runtime)
install(FILES "${repo}/docs/browser-connection.md"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}/docs" CONFIGURATIONS Profile Release COMPONENT Runtime)
install(FILES "${repo}/THIRD_PARTY_LICENSES"
  DESTINATION "${INSTALL_BUNDLE_LIB_DIR}" CONFIGURATIONS Profile Release COMPONENT Runtime)
