with dates as (

    select
        dateadd('day', row_number() over (order by seq4()) - 1, '2023-01-01'::date) as date_day
    from table(generator(rowcount => 731))

)

select
    to_number(to_char(date_day, 'YYYYMMDD')) as date_id,
    date_day,
    year(date_day)                           as year,
    month(date_day)                          as month,
    day(date_day)                            as day_of_month,
    dayofweekiso(date_day)                   as day_of_week_number,
    case dayofweekiso(date_day)
        when 1 then 'Lundi'
        when 2 then 'Mardi'
        when 3 then 'Mercredi'
        when 4 then 'Jeudi'
        when 5 then 'Vendredi'
        when 6 then 'Samedi'
        when 7 then 'Dimanche'
    end                                      as day_of_week_name,
    dayofweekiso(date_day) in (6, 7)         as is_weekend
from dates