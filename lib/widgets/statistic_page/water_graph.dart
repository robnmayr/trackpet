import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class WaterGraph extends StatefulWidget {
  final int spanIndex;
  const WaterGraph({super.key, required this.spanIndex});

  @override
  State<WaterGraph> createState() => _WaterGraphState();
}

class _WaterGraphState extends State<WaterGraph> {

  Box userBox = Hive.box("userBox");

  bool showAverage = false;

  DateTime now = DateTime.now();

  late int entryLength;
  late final List<Map<String, dynamic>> waterData;

  bool loading = true;

  List months = [
    'Jan',
    'Feb',
    'Mär',
    'Apr',
    'Mai',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Okt',
    'Nov',
    'Dez'
  ];

  @override
  void initState() {
    super.initState();

    entryLength = getEntryLength();
    waterData = getWaterData();

    setState(() =>loading = false);
  }

  int getEntryLength() {
    return userBox.get("waterData")["amount"].length;
  }

  List<Map<String, dynamic>> getWaterData() {
    List<Map<String, dynamic>> returnList = [];

    for(int i = 0; i < userBox.get("waterData")["amount"].length; i++) {
      Map<String, dynamic> map = {
        "amount": userBox.get("waterData")["amount"][i],
        "timestamp": userBox.get("waterData")["timestamp"][i]
      };

      returnList.add(map);
    }

    return returnList;
  }

  double getAmountInDay(DateTime day) {
    double intake = 0;

    for(int i = 0; i < entryLength; i++) {

      DateTime dt = DateTime.parse(waterData[i]["timestamp"]);

      if(widget.spanIndex == 1 || widget.spanIndex == 2) {
        if(dt.year == day.year && dt.month == day.month && dt.day == day.day) {
          intake += waterData[i]["amount"] / 1000;
        }
      } else {
        if(dt.year == day.year && dt.month == day.month) {
          intake += waterData[i]["amount"] / 30000;
        }
      }
    }

    return intake;
  }

  List<FlSpot> getSpots() {

    List<FlSpot> returnList = [];

    if(widget.spanIndex == 1) {
      for(int i = 1; i < 8; i++) {
        returnList.add(FlSpot(double.parse(i.toString()), getAmountInDay(DateTime(now.year, now.month, now.day - (7 - i)))));
      }
    } else if(widget.spanIndex == 2) {
      for(int i = 1; i < 31; i++) {
        returnList.add(FlSpot(double.parse(i.toString()), getAmountInDay(DateTime(now.year, now.month, now.day - (30 - i)))));
      }
    } else {
      for(int i = 1; i < 13; i++) {
        returnList.add(FlSpot(double.parse(i.toString()), getAmountInDay(DateTime(now.year, now.month - (12 - i), now.day))));
      }
    }
    return returnList;
  }

  double getAverage() {
    double average = 0;

    if(widget.spanIndex == 1) {
      for(int i = 0; i < 7; i++) {
        average += getAmountInDay(DateTime(now.year, now.month, now.day-i));
      }
      return average/7;
    } else if(widget.spanIndex == 2) {
      for(int i = 0; i < 30; i++) {
        average += getAmountInDay(DateTime(now.year, now.month, now.day-i));
      }
      return average/30;
    } else {
      for(int i = 0; i < 12; i++) {
        average += getAmountInDay(DateTime(now.year, now.month-i));
      }
      return average/12;
    }
  }

  String getToolText(int spotIndex, String value) {
    String text = "";

    DateTime now = DateTime.now();
    NumberFormat formatter = NumberFormat("00");

    if(widget.spanIndex == 1) {
      DateTime dateTime = DateTime(now.year, now.month, now.day - (6 - spotIndex));
      String convertedDateTime = "${formatter.format(double.parse(dateTime.day.toString()))}.${formatter.format(double.parse(dateTime.month.toString()))}";

      text = "$convertedDateTime:\n$value";
    } else if(widget.spanIndex == 2) {
      DateTime dateTime = DateTime(now.year, now.month, now.day - (29 - spotIndex));
      String convertedDateTime = "${formatter.format(double.parse(dateTime.day.toString()))}.${formatter.format(double.parse(dateTime.month.toString()))}";

      text = "$convertedDateTime:\n$value";
    } else {
      DateTime dateTime = DateTime(now.year, now.month - (11 - spotIndex));

      text = "${months[dateTime.month-1]}:\n$value";
    }

    return text;
  }

  @override
  Widget build(BuildContext context) {

    final Color primaryColor = Theme.of(context).colorScheme.primary;

    return Stack(
      children: [
        AspectRatio(
          aspectRatio: 1.70,
          child: Padding(
            padding: const EdgeInsets.only(
              right: 18,
              left: 12,
              top: 24,
              bottom: 12,
            ),
            child: loading ? CircularProgressIndicator(color: primaryColor) : LineChart(
              showAverage ? avgData() : mainData(),
            ),
          ),
        ),
        Positioned(
          top: 15,
          left: 15,
          child: SizedBox(
            width: 45,
            height: 34,
            child: TextButton(
              onPressed: () {
                setState(() {
                  showAverage = !showAverage;
                });
              },
              child: Text(
                'Ø',
                style: TextStyle(
                  fontSize: 12,
                  color: showAverage ? primaryColor.withOpacity(0.5) : primaryColor,
                ),
              ),
            ),
          ),
        ),
      ],
    );
    // return Text(tableLength.toString());
  }

  Widget bottomTitleWidgets(double value, TitleMeta meta) {

    DateTime current = DateTime.now();

    var style = Theme.of(context).textTheme.displaySmall;
    NumberFormat formatter = NumberFormat("00");

    Widget text;

    if(widget.spanIndex == 1) {
      switch (value.toInt()) {
        case 1:
          var date = DateTime(current.year, current.month, current.day-6);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 2:
          var date = DateTime(current.year, current.month, current.day-5);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 3:
          var date = DateTime(current.year, current.month, current.day-4);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 4:
          var date = DateTime(current.year, current.month, current.day-3);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 5:
          var date = DateTime(current.year, current.month, current.day-2);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 6:
          var date = DateTime(current.year, current.month, current.day-1);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 7:
          var date = DateTime(current.year, current.month, current.day);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        default:
          text = Text('', style: style);
          break;
      }
    }
    else if(widget.spanIndex == 2) {
      switch (value.toInt()) {
        case 1:
          var date = DateTime(current.year, current.month, current.day-30);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 5:
          var date = DateTime(current.year, current.month, current.day-26);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 10:
          var date = DateTime(current.year, current.month, current.day-21);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 15:
          var date = DateTime(current.year, current.month, current.day-16);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 20:
          var date = DateTime(current.year, current.month, current.day-11);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 25:
          var date = DateTime(current.year, current.month, current.day-6);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        case 30:
          var date = DateTime(current.year, current.month, current.day);
          text = Text("${formatter.format(double.parse(date.day.toString()))}.${formatter.format(double.parse(date.month.toString()))}.", style: style);
          break;
        default:
          text = Text('', style: style);
          break;
      }
    }
    else {
      switch (value.toInt()) {
        // case 1:
        //   var date = DateTime(current.year, current.month-11);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 2:
          var date = DateTime(current.year, current.month-10);
          text = Text(months[date.month-1], style: style);
          break;
        // case 3:
        //   var date = DateTime(current.year, current.month-9);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 4:
          var date = DateTime(current.year, current.month-8);
          text = Text(months[date.month-1], style: style);
          break;
        // case 5:
        //   var date = DateTime(current.year, current.month-7);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 6:
          var date = DateTime(current.year, current.month-6);
          text = Text(months[date.month-1], style: style);
          break;
        // case 7:
        //   var date = DateTime(current.year, current.month-5);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 8:
          var date = DateTime(current.year, current.month-4);
          text = Text(months[date.month-1], style: style);
          break;
        // case 9:
        //   var date = DateTime(current.year, current.month-3);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 10:
          var date = DateTime(current.year, current.month-2);
          text = Text(months[date.month-1], style: style);
          break;
        // case 11:
        //   var date = DateTime(current.year, current.month-1);
        //   text = Text(months[date.month-1], style: style);
        //   break;
        case 12:
          var date = DateTime(current.year, current.month);
          text = Text(months[date.month-1], style: style);
          break;
        default:
          text = Text('', style: style);
          break;
      }
    }

    return SideTitleWidget(
      axisSide: meta.axisSide,
      child: text,
    );
  }

  Widget leftTitleWidgets(double value, TitleMeta meta) {
    var style = Theme.of(context).textTheme.displaySmall;

    String text;
    if(widget.spanIndex == 1 || widget.spanIndex == 2) {
      switch (value.toInt()) {
        case 1:
          text = '1.0 l';
          break;
        case 2:
          text = '2.0 l';
          break;
        case 3:
          text = '3.0 l';
          break;
        default:
          return Container();
      }
    } else {
      switch (value.toInt()) {
        case 1:
          text = '30.0 l';
          break;
        case 2:
          text = '60.0 l';
          break;
        case 3:
          text = '90.0 l';
          break;
        default:
          return Container();
      }
    }

    return Text(text, style: style, textAlign: TextAlign.center);
  }

  LineChartData mainData() {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = Theme.of(context).colorScheme.tertiary;

    return LineChartData(
      lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
              tooltipBgColor: primaryColor,
              getTooltipItems: (touchedSpots) {
                return touchedSpots.map((touchedSpot) {
                  return LineTooltipItem(
                      // touchedSpot.y == 0 ? "kein Eintrag" : "test \n${touchedSpot.y.toStringAsFixed(2)}",
                      touchedSpot.y == 0 ? getToolText(touchedSpot.spotIndex, "kein Eintrag") : widget.spanIndex != 3 ? getToolText(touchedSpot.spotIndex, "${touchedSpot.y.toStringAsFixed(2)} l") : getToolText(touchedSpot.spotIndex, "${touchedSpot.y * 30} l"),
                      Theme.of(context).textTheme.labelMedium!
                  );
                }).toList();
              }
          )
      ),
      gridData: FlGridData(
        show: true,
        drawVerticalLine: true,
        horizontalInterval: 1,
        verticalInterval: 1,
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: textColor,
            strokeWidth: 1,
          );
        },
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: textColor,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            interval: 1,
            getTitlesWidget: bottomTitleWidgets,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            interval: 1,
            getTitlesWidget: leftTitleWidgets,
            reservedSize: 42,
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      minX: 1,
      maxX: widget.spanIndex == 1 ? 7 : widget.spanIndex == 2 ? 30 : 12,
      minY: 0,
      maxY: 4,
      lineBarsData: [
        LineChartBarData(
          spots: getSpots(),
          isCurved: true,
          color: primaryColor,
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: const FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
              show: true,
              color: primaryColor.withOpacity(0.4)
          ),
        ),
      ],
    );
  }

  LineChartData avgData() {

    final Color primaryColor = Theme.of(context).colorScheme.primary;
    final Color textColor = Theme.of(context).colorScheme.tertiary;

    return LineChartData(
      lineTouchData: LineTouchData(enabled: false),
      gridData: FlGridData(
        show: true,
        drawHorizontalLine: true,
        verticalInterval: 1,
        horizontalInterval: 1,
        getDrawingVerticalLine: (value) {
          return FlLine(
            color: textColor,
            strokeWidth: 1,
          );
        },
        getDrawingHorizontalLine: (value) {
          return FlLine(
            color: textColor,
            strokeWidth: 1,
          );
        },
      ),
      titlesData: FlTitlesData(
        show: true,
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            reservedSize: 30,
            getTitlesWidget: bottomTitleWidgets,
            interval: 1,
          ),
        ),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: leftTitleWidgets,
            reservedSize: 42,
            interval: 1,
          ),
        ),
        topTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
        rightTitles: AxisTitles(
          sideTitles: SideTitles(showTitles: false),
        ),
      ),
      borderData: FlBorderData(show: false,),
      minX: 1,
      maxX: widget.spanIndex == 1 ? 7 : widget.spanIndex == 2 ? 30 : 12,
      minY: 0,
      maxY: 4,
      lineBarsData: [
        LineChartBarData(
          spots: widget.spanIndex == 1 ? [
            FlSpot(1, getAverage()),
            FlSpot(2, getAverage()),
            FlSpot(3, getAverage()),
            FlSpot(4, getAverage()),
            FlSpot(5, getAverage()),
            FlSpot(6, getAverage()),
            FlSpot(7, getAverage()),
          ] : widget.spanIndex == 2 ? [
            FlSpot(1, getAverage()),
            FlSpot(2, getAverage()),
            FlSpot(3, getAverage()),
            FlSpot(4, getAverage()),
            FlSpot(5, getAverage()),
            FlSpot(6, getAverage()),
            FlSpot(7, getAverage()),
            FlSpot(8, getAverage()),
            FlSpot(9, getAverage()),
            FlSpot(10, getAverage()),
            FlSpot(11, getAverage()),
            FlSpot(12, getAverage()),
            FlSpot(13, getAverage()),
            FlSpot(14, getAverage()),
            FlSpot(15, getAverage()),
            FlSpot(16, getAverage()),
            FlSpot(17, getAverage()),
            FlSpot(18, getAverage()),
            FlSpot(19, getAverage()),
            FlSpot(20, getAverage()),
            FlSpot(21, getAverage()),
            FlSpot(22, getAverage()),
            FlSpot(23, getAverage()),
            FlSpot(24, getAverage()),
            FlSpot(25, getAverage()),
            FlSpot(26, getAverage()),
            FlSpot(27, getAverage()),
            FlSpot(28, getAverage()),
            FlSpot(29, getAverage()),
            FlSpot(30, getAverage()),
            // FlSpot(31, getAverage()),
          ] : [
            FlSpot(1, getAverage()),
            FlSpot(2, getAverage()),
            FlSpot(3, getAverage()),
            FlSpot(4, getAverage()),
            FlSpot(5, getAverage()),
            FlSpot(6, getAverage()),
            FlSpot(7, getAverage()),
            FlSpot(8, getAverage()),
            FlSpot(9, getAverage()),
            FlSpot(10, getAverage()),
            FlSpot(11, getAverage()),
            FlSpot(12, getAverage()),
          ],
          isCurved: true,
          color: primaryColor,
          barWidth: 5,
          isStrokeCapRound: true,
          dotData: FlDotData(
            show: false,
          ),
          belowBarData: BarAreaData(
              show: true,
              color: primaryColor.withOpacity(0.4)
          ),
        ),
      ],
    );
  }
}
