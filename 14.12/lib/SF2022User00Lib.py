"""
SF2022User00Lib — библиотека расчёта свободных временных интервалов
для формирования графика работы сотрудников.

Класс: Calculations
Метод: available_periods
"""

from datetime import time, timedelta, datetime


class Calculations:
    """Расчёт свободных периодов в рабочем дне сотрудника."""

    @staticmethod
    def available_periods(
        start_times: list,
        durations: list,
        begin_working_time: time,
        end_working_time: time,
        consultation_time: int,
    ) -> list:
        """
        Возвращает список свободных интервалов формата 'HH:mm-HH:mm'.

        Параметры:
            start_times — список time начала занятых промежутков
            durations — список int длительностей (минуты)
            begin_working_time — time начала рабочего дня
            end_working_time — time конца рабочего дня
            consultation_time — int минимальная длительность свободного слота (минуты)
        """
        if consultation_time <= 0:
            return []

        def to_minutes(t: time) -> int:
            return t.hour * 60 + t.minute

        def to_str(m: int) -> str:
            return f"{m // 60:02d}:{m % 60:02d}"

        work_start = to_minutes(begin_working_time)
        work_end = to_minutes(end_working_time)

        if work_end <= work_start or consultation_time > (work_end - work_start):
            return []

        # occupied intervals as (start_min, end_min)
        busy = []
        for st, dur in zip(start_times, durations):
            s = to_minutes(st)
            e = s + int(dur)
            busy.append((s, e))
        busy.sort(key=lambda x: x[0])

        # merge overlapping
        merged = []
        for s, e in busy:
            if merged and s <= merged[-1][1]:
                merged[-1] = (merged[-1][0], max(merged[-1][1], e))
            else:
                merged.append([s, e])

        # free gaps
        free = []
        cursor = work_start
        for s, e in merged:
            if s > cursor:
                free.append((cursor, s))
            cursor = max(cursor, e)
        if cursor < work_end:
            free.append((cursor, work_end))

        # split free into consultation_time slots
        result = []
        for fs, fe in free:
            t = fs
            while t + consultation_time <= fe:
                result.append(f"{to_str(t)}-{to_str(t + consultation_time)}")
                t += consultation_time

        return result
