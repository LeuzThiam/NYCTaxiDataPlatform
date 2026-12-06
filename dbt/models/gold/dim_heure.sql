with hours as (

    select
        row_number() over (order by seq4()) - 1 as hour_id
    from table(generator(rowcount => 24))

)

select
    hour_id,
    lpad(hour_id::varchar, 2, '0') || ':00' as hour_label,
    case
        when hour_id < 6  then 'Nuit'
        when hour_id < 12 then 'Matin'
        when hour_id < 18 then 'Après-midi'
        else 'Soir'
    end as day_period
from hours