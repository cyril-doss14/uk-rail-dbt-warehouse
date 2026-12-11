{% macro arrival_delay_minutes(scheduled, actual) -%}
    {# The source has times only. Assume the nearer day and clamp early arrivals. #}
    greatest(0, ((date_diff('minute', {{ scheduled }}, {{ actual }}) + 2160) % 1440) - 720)
{%- endmacro %}
