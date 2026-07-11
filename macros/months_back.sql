{% macro months_back(n_months) %}
{#-
    Returns the first day of the month, n_months back from today.
    Centralizes the "how far back does the revenue window go" logic
    so every model asks the same question the same way instead of
    hardcoding "-6" in five different places.

    Usage:  where order_date >= {{ months_back(var('months_of_history')) }}
-#}
    dateadd(month, -{{ n_months }}, date_trunc('month', current_date()))
{% endmacro %}
