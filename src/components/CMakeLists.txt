qt_add_library(md3e_components SHARED)

set_source_files_properties(SnackbarDefaults/SnackbarDefaults.qml SwitchDefaults/SwitchDefaults.qml
    TabRowDefaults/TabRowDefaults.qml
    TextFieldDefaults/TextFieldDefaults.qml
    OutlinedTextFieldDefaults/OutlinedTextFieldDefaults.qml
    TextFieldLineLimits/TextFieldLineLimits.qml
    TextFieldLabelPosition/TextFieldLabelPosition.qml
    PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
set(component_files
    TextField/FieldControl.qml
    TextField/TextField.qml
    TextFieldDefaults/TextFieldDefaults.qml
    OutlinedTextField/OutlinedTextField.qml
    OutlinedTextFieldDefaults/OutlinedTextFieldDefaults.qml
    TextFieldLineLimits/TextFieldLineLimits.qml
    TextFieldLabelPosition/TextFieldLabelPosition.qml
    TextFieldColors/TextFieldColors.qml
    Tab/Tab.qml
    Tab/TabButton.qml
    LeadingIconTab/LeadingIconTab.qml
    PrimaryTabRow/PrimaryTabRow.qml
    PrimaryTabRow/TabStrip.qml
    PrimaryTabRow/ScrollableTabStrip.qml
    SecondaryTabRow/SecondaryTabRow.qml
    PrimaryScrollableTabRow/PrimaryScrollableTabRow.qml
    SecondaryScrollableTabRow/SecondaryScrollableTabRow.qml
    TabRowDefaults/TabRowDefaults.qml
    Switch/Switch.qml
    SwitchDefaults/SwitchDefaults.qml
    SwitchColors/SwitchColors.qml
    Snackbar/Snackbar.qml
    SnackbarDefaults/SnackbarDefaults.qml
    SnackbarData/SnackbarData.qml
    SnackbarDuration/SnackbarDuration.qml
    SnackbarResult/SnackbarResult.qml
    SnackbarVisuals/SnackbarVisuals.qml
    SnackbarHost/SnackbarHost.qml
    SnackbarHostState/SnackbarHostState.qml
    Slider/Slider.qml
    Slider/SliderControl.qml
    Slider/SliderGeometry.qml
    Slider/SliderFocus.qml
    SliderState/SliderScale.qml
    VerticalSlider/VerticalSlider.qml
    RangeSlider/RangeSlider.qml
    SliderState/SliderState.qml
    RangeSliderState/RangeSliderState.qml
    SliderDefaults/SliderDefaults.qml
    SliderDefaults/SliderColors.qml
    SliderDefaults/SliderThumb.qml
    SliderDefaults/SliderTrack.qml
    SliderDefaults/SliderValueIndicator.qml
    SideSheet/SideSheet.qml
    SideSheet/SideSheetPanel.qml
    ModalSideSheet/ModalSideSheet.qml
    SheetState/SheetState.qml
    SheetState/SheetSurface.qml
    SheetState/SheetScroll.qml
    SheetState/SheetPopup.qml
    BottomSheetDefaults/BottomSheetDefaults.qml
    BottomSheet/BottomSheet.qml
    BottomSheet/SheetPanel.qml
    ModalBottomSheet/ModalBottomSheet.qml
    TopAppBar/AppBarFrame.qml
    TopAppBar/AppBarLabel.qml
    TopAppBar/TitleAppBar.qml
    TopAppBar/TopAppBar.qml
    SearchBarScrollState/SearchBarScrollState.qml
    TopAppBarState/TopAppBarState.qml
    TopAppBarDefaults/TopAppBarDefaults.qml
    TopAppBarDefaults/AppBarScrollBehavior.qml
    TopAppBarDefaults/AppBarScrollState.qml
    TopAppBarDefaults/TopAppBarScrollBehavior.qml
    AppBarWithSearch/AppBarWithSearch.qml
    MediumFlexibleTopAppBar/MediumFlexibleTopAppBar.qml
    LargeFlexibleTopAppBar/LargeFlexibleTopAppBar.qml
    Badge/Badge.qml
    Button/Button.qml
    Button/ButtonSurface.qml
    Button/SurfaceShadow.qml
    ButtonGroup/ButtonGroup.qml
    Card/Card.qml
    Carousel/Carousel.qml
    Carousel/CarouselLayout.qml
    Carousel/CarouselItem.qml
    CheckBox/CheckBox.qml
    Chip/Chip.qml
    DatePicker/DatePicker.qml
    DatePicker/DateModel.qml
    DatePicker/DateField.qml
    DatePicker/DatePanel.qml
    DatePicker/DateMonth.qml
    DatePicker/DateMotion.qml
    DatePicker/DateCell.qml
    Dialog/Dialog.qml
    Dialog/DialogPopup.qml
    Dialog/DialogMotion.qml
    Divider/Divider.qml
    ExtendedFloatingActionButton/ExtendedFloatingActionButton.qml
    FloatingActionButton/FabBase.qml
    FloatingActionButton/FloatingActionButton.qml
    FloatingActionButtonMenu/FloatingActionButtonMenu.qml
    IconButton/IconButton.qml
    List/List.qml
    ListItem/ListItem.qml
    ListItem/ListMotion.qml
    LoadingIndicator/LoadingIndicator.qml
    LoadingIndicator/LoadingShapes.qml
    ProgressIndicator/ProgressIndicator.qml
    ProgressIndicator/ProgressMath.qml
    Menu/Menu.qml
    Menu/MenuMotion.qml
    Menu/MenuPanel.qml
    NavigationBar/NavigationBar.qml
    NavigationBar/NavigationGroup.qml
    NavigationBarItem/NavigationBarItem.qml
    NavigationBarItem/NavigationDestination.qml
    NavigationRail/NavigationRail.qml
    NavigationRailItem/NavigationRailItem.qml
    RadioButton/RadioButton.qml
    RippleEffect/RippleEffect.qml
    ScrollField/ScrollField.qml
    ScrollField/ScrollWheel.qml
    ScrollFieldState/ScrollFieldState.qml
    SearchBar/SearchBar.qml
    SearchBar/SearchSurface.qml
    SearchBar/SearchOverlay.qml
    SearchBarDefaults/SearchBarDefaults.qml
    SearchBarDefaults/SearchInput.qml
    SearchBarState/SearchBarState.qml
    ExpandedFullScreenContainedSearchBar/ExpandedFullScreenContainedSearchBar.qml
    ExpandedDockedSearchBarWithGap/ExpandedDockedSearchBarWithGap.qml
    SplitButton/SplitButton.qml
    StateLayer/StateLayer.qml
    TimePicker/TimePicker.qml
    TimePicker/TimePanel.qml
    TimePicker/TimeField.qml
    TimePicker/TimeDial.qml
    TimePicker/TimeMotion.qml
    Tooltip/Tooltip.qml
)
foreach(file IN LISTS component_files)
    get_filename_component(component "${file}" DIRECTORY)
    get_filename_component(filename "${file}" NAME)
    set_source_files_properties("${file}" PROPERTIES QT_RESOURCE_ALIAS "${filename}")
    if(NOT file STREQUAL "${component}/${component}.qml")
        set_source_files_properties("${file}" PROPERTIES QT_QML_INTERNAL_TYPE TRUE)
    endif()
endforeach()

qt_add_qml_module(md3e_components
    URI MD3E.Components
    VERSION 1.0
    DEPENDENCIES MD3E.Color MD3E.Theme MD3E.Icons
    QML_FILES ${component_files}
)

target_link_libraries(md3e_components PUBLIC
    md3e_color
    md3e_theme
    md3e_icons
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
)
