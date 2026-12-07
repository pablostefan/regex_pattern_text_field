import 'dart:ui' show BoxHeightStyle, BoxWidthStyle;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:regex_pattern_text_field/controllers/regex_pattern_text_editing_controller.dart';
import 'package:regex_pattern_text_field/models/regex_pattern_matched.dart';
import 'package:regex_pattern_text_field/models/regex_pattern_text_style.dart';

/// Signature for callbacks invoked when the token at the cursor matches a rule.
typedef RegexPatternMatchCallback =
    void Function(RegexPatternMatched<Object?> model);

/// Signature for aggregate callbacks receiving all active matches and the full
/// text value.
typedef RegexPatternAggregateCallback =
    void Function(
      List<RegexPatternMatched<Object?>> regexPatternMatchedList,
      String text,
    );

/// A Material [TextField] wrapper that highlights regex matches in real time
/// and emits typed match metadata via callbacks.
class RegexPatternTextField extends StatefulWidget {
  /// {@macro flutter.widgets.editableText.groupId}
  final Object groupId;

  /// Whether built-in default patterns (`email`, `url`, `hashtag`, `mention`)
  /// are included alongside [regexPatternStyles]. Defaults to `true`.
  final bool defaultRegexPatternStyles;

  /// Custom regex styling rules evaluated before default rules.
  final List<RegexPatternTextStyle<Object?>>? regexPatternStyles;

  /// Invoked when the text at the cursor matches a configured rule.
  final RegexPatternMatchCallback? onMatch;

  /// Invoked when the non-whitespace token at the cursor matches no rule.
  final ValueChanged<String>? onNonMatch;

  /// Optional external controller managing the edited text and pattern rules.
  ///
  /// When omitted, an internal [RegexPatternTextEditingController] is created
  /// and automatically disposed with this widget.
  final RegexPatternTextEditingController? regexPatternController;

  /// Defines the keyboard focus for this widget.
  final FocusNode? focusNode;

  /// The decoration to show around the text field.
  ///
  /// Pass `null` to remove the decoration entirely.
  final InputDecoration? decoration;

  /// The type of keyboard to use for editing the text.
  final TextInputType? keyboardType;

  /// The type of action button to use for the keyboard.
  final TextInputAction? textInputAction;

  /// Configures how the platform keyboard selects an uppercase or lowercase
  /// keyboard.
  final TextCapitalization textCapitalization;

  /// The style to use for non-matching text being edited.
  final TextStyle? style;

  /// {@macro flutter.widgets.editableText.strutStyle}
  final StrutStyle? strutStyle;

  /// How the text should be aligned horizontally.
  final TextAlign textAlign;

  /// How the text should be aligned vertically within the input box.
  final TextAlignVertical? textAlignVertical;

  /// The directionality of the text.
  final TextDirection? textDirection;

  /// Whether the text can be changed.
  final bool readOnly;

  /// Whether to show cursor.
  final bool? showCursor;

  /// Whether this text field should focus itself if nothing else is already
  /// focused.
  final bool autofocus;

  /// Character used for obscuring text if [obscureText] is `true`.
  final String obscuringCharacter;

  /// Whether to hide the text being edited.
  final bool obscureText;

  /// Whether to enable autocorrection.
  final bool? autocorrect;

  /// {@macro flutter.services.TextInputConfiguration.smartDashesType}
  final SmartDashesType? smartDashesType;

  /// {@macro flutter.services.TextInputConfiguration.smartQuotesType}
  final SmartQuotesType? smartQuotesType;

  /// {@macro flutter.services.TextInputConfiguration.enableSuggestions}
  final bool enableSuggestions;

  /// The maximum number of lines to show at one time, wrapping if necessary.
  final int? maxLines;

  /// The minimum number of lines to occupy when the content spans fewer lines.
  final int? minLines;

  /// Whether this widget's height will be sized to fill its parent.
  final bool expands;

  /// The maximum number of characters (Unicode scalar values) to allow.
  final int? maxLength;

  /// Determines how the [maxLength] limit should be enforced.
  final MaxLengthEnforcement? maxLengthEnforcement;

  /// Called when the user initiates a change to the text field's value, with
  /// all resolved matches and the current text.
  final RegexPatternAggregateCallback? onChanged;

  /// Called when the user submits editable content (for example, pressing done).
  final VoidCallback? onEditingComplete;

  /// Called when the user indicates they are done editing, receiving all
  /// resolved matches and the submitted text.
  final RegexPatternAggregateCallback? onSubmitted;

  /// Callback for receiving private commands from the input method.
  final AppPrivateCommandCallback? onAppPrivateCommand;

  /// Optional input validation and formatting overrides.
  final List<TextInputFormatter>? inputFormatters;

  /// Whether the text field is interactive.
  final bool? enabled;

  /// How thick the cursor will be.
  final double cursorWidth;

  /// How tall the cursor will be.
  final double? cursorHeight;

  /// How rounded the corners of the cursor should be.
  final Radius? cursorRadius;

  /// Whether the cursor will animate from fully transparent to fully opaque
  /// during each cursor blink.
  final bool? cursorOpacityAnimates;

  /// The color of the cursor.
  final Color? cursorColor;

  /// Controls how tall the selection highlight boxes are computed to be.
  final BoxHeightStyle? selectionHeightStyle;

  /// Controls how wide the selection highlight boxes are computed to be.
  final BoxWidthStyle? selectionWidthStyle;

  /// The appearance of the keyboard (iOS only).
  final Brightness? keyboardAppearance;

  /// Configures padding to edges surrounding a [Scrollable] when scrolling into
  /// view.
  final EdgeInsets scrollPadding;

  /// Determines the way that drag start behavior is handled.
  final DragStartBehavior dragStartBehavior;

  /// The [ScrollController] to use when vertically scrolling the input.
  final ScrollController? scrollController;

  /// The [ScrollPhysics] to use when vertically scrolling the input.
  final ScrollPhysics? scrollPhysics;

  /// A list of strings that helps the autofill service identify the type of
  /// this text input.
  final Iterable<String>? autofillHints;

  /// Restoration ID to save and restore the state of the text field.
  final String? restorationId;

  /// Whether to enable user interface affordances for changing the text
  /// selection.
  final bool? enableInteractiveSelection;

  /// Whether to select all text when this field gains focus.
  final bool? selectAllOnFocus;

  /// Optional delegate for building the text selection handles and toolbar.
  final TextSelectionControls? selectionControls;

  /// Called for each distinct tap except for every second tap of a double tap.
  final GestureTapCallback? onTap;

  /// The cursor for a mouse pointer when it enters or is hovering over the
  /// widget.
  final MouseCursor? mouseCursor;

  /// Callback that generates a custom [InputDecoration.counter] widget.
  final InputCounterWidgetBuilder? buildCounter;

  /// Whether to enable personalized learning for the IME.
  final bool enableIMEPersonalizedLearning;

  /// Whether inline predictive text is enabled on supported platforms.
  final bool? enableInlinePrediction;

  /// The content will be clipped (or not) according to this option.
  final Clip clipBehavior;

  /// Whether this widget can request focus.
  final bool canRequestFocus;

  /// Configuration of handler for media content inserted via the system input
  /// method.
  final ContentInsertionConfiguration? contentInsertionConfiguration;

  /// Builds the text selection toolbar when requested by the user.
  final EditableTextContextMenuBuilder? contextMenuBuilder;

  /// The configuration for the magnifier of this text field.
  final TextMagnifierConfiguration? magnifierConfiguration;

  /// Called for each tap that occurs outside of the [TextField] tap region.
  final TapRegionCallback? onTapOutside;

  /// Called when a pointer-up event occurs outside of the [TextField] tap
  /// region.
  final TapRegionUpCallback? onTapUpOutside;

  /// Configuration that details how spell check should be performed.
  final SpellCheckConfiguration? spellCheckConfiguration;

  /// Controls the undo/redo history of this text field.
  final UndoHistoryController? undoController;

  /// Represents the interactive "state" of this widget in terms of a set of
  /// [WidgetState]s.
  final WidgetStatesController? statesController;

  /// Whether pointer events are ignored on this text field.
  final bool? ignorePointers;

  /// The color of the cursor when the [InputDecorator] is showing an error.
  final Color? cursorErrorColor;

  /// Whether [onTap] should be called for every tap, even when selecting text.
  final bool onTapAlwaysCalled;

  /// Whether stylus handwriting input is enabled.
  final bool stylusHandwritingEnabled;

  /// Optional list of locales used to guide keyboard layout and hint selection.
  final List<Locale>? hintLocales;

  /// Creates a [RegexPatternTextField] forwarding options to [TextField].
  const RegexPatternTextField({
    super.key,
    this.groupId = EditableText,
    this.focusNode,
    this.undoController,
    this.decoration = const InputDecoration(),
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.style,
    this.strutStyle,
    this.textAlign = TextAlign.start,
    this.textAlignVertical,
    this.textDirection,
    this.readOnly = false,
    this.showCursor,
    this.autofocus = false,
    this.statesController,
    this.obscuringCharacter = '•',
    this.obscureText = false,
    this.autocorrect,
    this.enableSuggestions = true,
    this.maxLines = 1,
    this.minLines,
    this.expands = false,
    this.maxLength,
    this.maxLengthEnforcement,
    this.onChanged,
    this.onEditingComplete,
    this.onSubmitted,
    this.onAppPrivateCommand,
    this.inputFormatters,
    this.enabled,
    this.ignorePointers,
    this.cursorWidth = 2.0,
    this.cursorHeight,
    this.cursorRadius,
    this.cursorOpacityAnimates,
    this.cursorColor,
    this.cursorErrorColor,
    this.selectionHeightStyle,
    this.selectionWidthStyle,
    this.keyboardAppearance,
    this.scrollPadding = const EdgeInsets.all(20.0),
    this.dragStartBehavior = DragStartBehavior.start,
    this.selectAllOnFocus,
    this.selectionControls,
    this.onTap,
    this.onTapAlwaysCalled = false,
    this.onTapOutside,
    this.onTapUpOutside,
    this.mouseCursor,
    this.buildCounter,
    this.scrollController,
    this.scrollPhysics,
    this.autofillHints = const <String>[],
    this.contentInsertionConfiguration,
    this.clipBehavior = Clip.hardEdge,
    this.restorationId,
    this.stylusHandwritingEnabled =
        EditableText.defaultStylusHandwritingEnabled,
    this.enableIMEPersonalizedLearning = true,
    this.enableInlinePrediction,
    this.contextMenuBuilder = _defaultContextMenuBuilder,
    this.canRequestFocus = true,
    this.spellCheckConfiguration,
    this.magnifierConfiguration,
    this.hintLocales,
    this.regexPatternController,
    this.regexPatternStyles,
    this.keyboardType,
    this.defaultRegexPatternStyles = true,
    this.onMatch,
    this.onNonMatch,
    this.smartDashesType,
    this.smartQuotesType,
    this.enableInteractiveSelection,
  });

  static Widget _defaultContextMenuBuilder(
    BuildContext context,
    EditableTextState editableTextState,
  ) {
    return AdaptiveTextSelectionToolbar.editableText(
      editableTextState: editableTextState,
    );
  }

  @override
  State<RegexPatternTextField> createState() => _RegexPatternTextFieldState();
}

class _RegexPatternTextFieldState extends State<RegexPatternTextField> {
  RegexPatternTextEditingController? _internalController;

  RegexPatternTextEditingController get _effectiveController =>
      widget.regexPatternController ?? _internalController!;

  @override
  void initState() {
    super.initState();
    if (widget.regexPatternController == null) {
      _internalController = RegexPatternTextEditingController();
    }
    _effectiveController.setRegexPatternStyle(
      widget.regexPatternStyles,
      widget.defaultRegexPatternStyles,
      notify: false,
    );
    if (widget.onMatch != null) {
      _effectiveController.setOnMatch(widget.onMatch);
    }
    if (widget.onNonMatch != null) {
      _effectiveController.setOnNonMatch(widget.onNonMatch);
    }
  }

  @override
  void didUpdateWidget(covariant RegexPatternTextField oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.regexPatternController != oldWidget.regexPatternController) {
      if (oldWidget.regexPatternController == null) {
        _internalController?.dispose();
        _internalController = null;
      } else {
        final oldExternal = oldWidget.regexPatternController!;
        if (oldWidget.onMatch != null &&
            oldExternal.onMatch == oldWidget.onMatch) {
          oldExternal.setOnMatch(null);
        }
        if (oldWidget.onNonMatch != null &&
            oldExternal.onNonMatch == oldWidget.onNonMatch) {
          oldExternal.setOnNonMatch(null);
        }
      }

      if (widget.regexPatternController == null) {
        _internalController = RegexPatternTextEditingController();
      }

      _effectiveController.setRegexPatternStyle(
        widget.regexPatternStyles,
        widget.defaultRegexPatternStyles,
        notify: false,
      );
      if (widget.onMatch != null) {
        _effectiveController.setOnMatch(widget.onMatch);
      }
      if (widget.onNonMatch != null) {
        _effectiveController.setOnNonMatch(widget.onNonMatch);
      }
      return;
    }

    if (widget.defaultRegexPatternStyles !=
            oldWidget.defaultRegexPatternStyles ||
        !listEquals(widget.regexPatternStyles, oldWidget.regexPatternStyles)) {
      _effectiveController.setRegexPatternStyle(
        widget.regexPatternStyles,
        widget.defaultRegexPatternStyles,
        notify: false,
      );
    }

    if (widget.onMatch != oldWidget.onMatch) {
      _effectiveController.setOnMatch(widget.onMatch);
    }

    if (widget.onNonMatch != oldWidget.onNonMatch) {
      _effectiveController.setOnNonMatch(widget.onNonMatch);
    }
  }

  @override
  void dispose() {
    if (_internalController != null) {
      _internalController!.dispose();
      _internalController = null;
    } else {
      final external = widget.regexPatternController!;
      if (widget.onMatch != null && external.onMatch == widget.onMatch) {
        external.setOnMatch(null);
      }
      if (widget.onNonMatch != null &&
          external.onNonMatch == widget.onNonMatch) {
        external.setOnNonMatch(null);
      }
    }
    super.dispose();
  }

  void _regexPatternOnChange(String text) => widget.onChanged?.call(
    _effectiveController.regexPatternMatchedList,
    text,
  );

  void _regexPatternOnSubmitted(String text) => widget.onSubmitted?.call(
    _effectiveController.regexPatternMatchedList,
    text,
  );

  @override
  Widget build(BuildContext context) {
    return TextField(
      groupId: widget.groupId,
      controller: _effectiveController,
      canRequestFocus: widget.canRequestFocus,
      clipBehavior: widget.clipBehavior,
      contentInsertionConfiguration: widget.contentInsertionConfiguration,
      contextMenuBuilder: widget.contextMenuBuilder,
      dragStartBehavior: widget.dragStartBehavior,
      inputFormatters: widget.inputFormatters,
      magnifierConfiguration: widget.magnifierConfiguration,
      onAppPrivateCommand: widget.onAppPrivateCommand,
      onChanged: widget.onChanged != null ? _regexPatternOnChange : null,
      onTapOutside: widget.onTapOutside,
      onTapUpOutside: widget.onTapUpOutside,
      restorationId: widget.restorationId,
      stylusHandwritingEnabled: widget.stylusHandwritingEnabled,
      spellCheckConfiguration: widget.spellCheckConfiguration,
      undoController: widget.undoController,
      enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
      enableInlinePrediction: widget.enableInlinePrediction,
      textAlignVertical: widget.textAlignVertical,
      obscureText: widget.obscureText,
      obscuringCharacter: widget.obscuringCharacter,
      smartDashesType: widget.smartDashesType,
      smartQuotesType: widget.smartQuotesType,
      strutStyle: widget.strutStyle,
      selectionControls: widget.selectionControls,
      selectAllOnFocus: widget.selectAllOnFocus,
      mouseCursor: widget.mouseCursor,
      cursorOpacityAnimates: widget.cursorOpacityAnimates,
      cursorHeight: widget.cursorHeight,
      selectionHeightStyle: widget.selectionHeightStyle,
      selectionWidthStyle: widget.selectionWidthStyle,
      maxLines: widget.maxLines,
      minLines: widget.minLines,
      maxLength: widget.maxLength,
      focusNode: widget.focusNode,
      keyboardType: widget.keyboardType,
      keyboardAppearance: widget.keyboardAppearance,
      textInputAction: widget.textInputAction,
      textCapitalization: widget.textCapitalization,
      style: widget.style,
      textAlign: widget.textAlign,
      textDirection: widget.textDirection,
      readOnly: widget.readOnly,
      showCursor: widget.showCursor,
      autofocus: widget.autofocus,
      autocorrect: widget.autocorrect,
      maxLengthEnforcement: widget.maxLengthEnforcement,
      cursorColor: widget.cursorColor,
      cursorRadius: widget.cursorRadius,
      cursorWidth: widget.cursorWidth,
      buildCounter: widget.buildCounter,
      autofillHints: widget.autofillHints,
      decoration: widget.decoration,
      expands: widget.expands,
      onEditingComplete: widget.onEditingComplete,
      onTap: widget.onTap,
      onSubmitted: widget.onSubmitted != null ? _regexPatternOnSubmitted : null,
      enabled: widget.enabled,
      enableInteractiveSelection: widget.enableInteractiveSelection,
      enableSuggestions: widget.enableSuggestions,
      scrollController: widget.scrollController,
      scrollPadding: widget.scrollPadding,
      scrollPhysics: widget.scrollPhysics,
      statesController: widget.statesController,
      ignorePointers: widget.ignorePointers,
      cursorErrorColor: widget.cursorErrorColor,
      onTapAlwaysCalled: widget.onTapAlwaysCalled,
      hintLocales: widget.hintLocales,
    );
  }
}
