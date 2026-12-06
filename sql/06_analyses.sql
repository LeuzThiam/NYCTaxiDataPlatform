select
    z.zone_name,
    z.borough,
    count(*)                       as nb_courses,
    round(sum(f.total_amount), 0)  as revenu_total
from NYC_TAXI.GOLD.FCT_TRIPS f
join NYC_TAXI.GOLD.DIM_ZONE z on f.pickup_zone_id = z.zone_id
group by 1, 2
order by revenu_total desc
limit 10;

select
    d.day_of_week_number,
    d.day_of_week_name,
    count(*)                       as nb_courses,
    round(sum(f.total_amount), 0)  as revenu_total
from NYC_TAXI.GOLD.FCT_TRIPS f
join NYC_TAXI.GOLD.DIM_DATE d on f.pickup_date_id = d.date_id
group by 1, 2
order by 1;

select
    h.hour_label,
    h.day_period,
    count(*)                       as nb_courses,
    round(sum(f.total_amount), 0)  as revenu_total
from NYC_TAXI.GOLD.FCT_TRIPS f
join NYC_TAXI.GOLD.DIM_HEURE h on f.pickup_hour_id = h.hour_id
group by 1, 2
order by 1;