import 'package:flutter/material.dart';
import 'package:home_rent/utils/utils.dart';
import 'package:home_rent/widgets/widgets.dart';

class TileRow extends StatelessWidget {
  final String label;
  final Color? labelColor;
  final String? rowValue;
  final String? rowValueKey;
  final bool? disableDivider;
  final bool disableTopDivider;
  final Color? backgroundColor;
  final GestureTapCallback? onTap;
  final bool disabled;
  final bool isVisible;

  const TileRow({
    required this.label,                    // required non-nullable
    this.labelColor,
    this.rowValue,
    this.rowValueKey,
    this.disableDivider,
    this.onTap,
    this.disabled = false,
    this.backgroundColor,
    this.isVisible = true,
    this.disableTopDivider = true,
    super.key,                               // null-safe key
  });

  @override
  Widget build(BuildContext context) {
    Screen size = Screen(MediaQuery.of(context).size);

    return VisibleWidget(
      visibility: isVisible ? VisibilityFlag.visible : VisibilityFlag.gone,
      child: Column(
        children: <Widget>[
          // Top Divider
          VisibleWidget(
            visibility: disableTopDivider != true
                ? VisibilityFlag.visible
                : VisibilityFlag.gone,
            child: Divider(height: 1.0, indent: 10.0, color: dividerColor),
          ),

          // Row
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: disabled ? null : onTap,
            child: Container(
              color: backgroundColor,
              padding: EdgeInsets.only(
                right: size.getWidthPx(12),
                left: size.getWidthPx(2),
                bottom: size.getWidthPx(4),
                top: size.getWidthPx(4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Label
                  Expanded(
                    flex: 1,
                    child: Padding(
                      padding: EdgeInsets.all(size.getWidthPx(8)),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: 'Exo2',
                          fontSize: 14.0,
                          color: disabled
                              ? disabledTextColour
                              : labelColor ?? textPrimaryDarkColor,
                        ),
                      ),
                    ),
                  ),

                  // Row Value + Arrow
                  rowValue == null || rowValue!.isEmpty
                      ? Icon(
                          Icons.arrow_forward_ios,
                          size: size.getWidthPx(12),
                        )
                      : Expanded(
                          flex: 1,
                          child: Container(
                            alignment: Alignment.centerRight,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: <Widget>[
                                Expanded(
                                  flex: 1,
                                  child: Container(
                                    alignment: Alignment.centerRight,
                                    child: Text(
                                      rowValue!,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontFamily: 'Exo2',
                                        fontSize: 15.0,
                                        color: disabled
                                            ? disabledTextColour
                                            : labelColor ?? textPrimaryDarkColor,
                                      ),
                                      key: rowValueKey != null
                                          ? Key(rowValueKey!)
                                          : null,
                                    ),
                                  ),
                                ),
                                SizedBox(width: size.getWidthPx(4)),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  size: size.getWidthPx(12),
                                  color: disabled
                                      ? disabledTextColour
                                      : labelColor ?? textPrimaryDarkColor,
                                ),
                              ],
                            ),
                          ),
                        ),
                ],
              ),
            ),
          ),

          // Bottom Divider
          VisibleWidget(
            visibility: disableDivider != true
                ? VisibilityFlag.visible
                : VisibilityFlag.gone,
            child: Divider(
              height: 1.0,
              indent: size.getWidthPx(2),
              color: dividerColor,
            ),
          ),
        ],
      ),
    );
  }
}
