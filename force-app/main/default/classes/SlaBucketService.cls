public with sharing class SlaBucketService {

    // ==== CONFIGURE YOUR DAILY WINDOW HERE ====
    // e.g., 08:00–17:30
    private static final Integer WORK_START_HOUR   = 8;
    private static final Integer WORK_START_MINUTE = 0;   // set 30 if your start is 08:30
    private static final Integer WORK_END_HOUR     = 17;
    private static final Integer WORK_END_MINUTE   = 30;

    public class Request {
        @InvocableVariable(required=true) public Datetime startDt;
        @InvocableVariable(required=true) public Datetime endDt;
    }
    public class Result {
        @InvocableVariable public Decimal workHours;    // Weekday (Work Time)
        @InvocableVariable public Decimal weekendHours; // Weekend (Sat/Sun within window)
        @InvocableVariable public Decimal offHours;     // Weekday (Off Time)
    }

    @InvocableMethod(label='Compute SLA Buckets (Windowed)' description='Splits into Weekday Work, Weekend (in window), and Off')
    public static List<Result> compute(List<Request> reqs) {
        List<Result> out = new List<Result>();
        for (Request r : reqs) {
            Result res = new Result();
            if (r == null || r.startDt == null || r.endDt == null || r.endDt <= r.startDt) {
                res.workHours = 0; res.weekendHours = 0; res.offHours = 0;
                out.add(res);
                continue;
            }

            // Total hours across the whole interval
            Decimal totalHours = hoursBetween(r.startDt, r.endDt);

            // Sum hours inside the daily window on weekdays (Mon–Fri)
            Decimal weekdayWorkHours = sumWindowHours(r.startDt, r.endDt, /*includeWeekend=*/false);

            // Sum hours inside the daily window on weekend (Sat–Sun)
            Decimal weekendHours     = sumWindowHours(r.startDt, r.endDt, /*includeWeekend=*/true);

            // Off time = total – in-window(weekdays) – in-window(weekend)
            Decimal offHours = totalHours - weekdayWorkHours - weekendHours;
            if (offHours < 0) offHours = 0;

            res.workHours    = round2(weekdayWorkHours);
            res.weekendHours = round2(weekendHours);
            res.offHours     = round2(offHours);
            out.add(res);
        }
        return out;
    }

    // Loops day-by-day, clipping to the configured window each day
    private static Decimal sumWindowHours(Datetime startDt, Datetime endDt, Boolean includeWeekend) {
        Decimal hours = 0;
        Date curDate  = startDt.date();
        Date lastDate = endDt.date();

        while (curDate <= lastDate) {
            // Day boundaries in the org/user TZ
            Datetime dayStart = Datetime.newInstance(curDate, Time.newInstance(0,0,0,0));
            Datetime dayEnd   = dayStart.addDays(1);

            // Segment of our span that lies within this day
            Datetime segStart = (startDt > dayStart) ? startDt : dayStart;
            Datetime segEnd   = (endDt < dayEnd)   ? endDt   : dayEnd;

            if (segEnd > segStart) {
                // ISO weekday: 1=Mon ... 7=Sun
                Integer isoDow = Integer.valueOf(Datetime.newInstance(curDate, Time.newInstance(0,0,0,0)).format('u'));
                Boolean isWeekend = (isoDow == 6 || isoDow == 7); // Sat or Sun
                if ( (includeWeekend && isWeekend) || (!includeWeekend && !isWeekend) ) {
                    // Daily work window
                    Datetime winStart = Datetime.newInstance(curDate, Time.newInstance(WORK_START_HOUR, WORK_START_MINUTE, 0, 0));
                    Datetime winEnd   = Datetime.newInstance(curDate, Time.newInstance(WORK_END_HOUR, WORK_END_MINUTE, 0, 0));

                    // Overlap of [segStart, segEnd] with [winStart, winEnd]
                    Datetime clipStart = (segStart > winStart) ? segStart : winStart;
                    Datetime clipEnd   = (segEnd   < winEnd)   ? segEnd   : winEnd;

                    if (clipEnd > clipStart) {
                        hours += hoursBetween(clipStart, clipEnd);
                    }
                }
            }
            curDate = curDate.addDays(1);
        }
        return hours;
    }

    private static Decimal hoursBetween(Datetime a, Datetime b) {
        return Decimal.valueOf(b.getTime() - a.getTime()) / (1000 * 60 * 60);
    }
    private static Decimal round2(Decimal d) {
        return d == null ? 0 : d.setScale(2, RoundingMode.HALF_UP);
    }
}