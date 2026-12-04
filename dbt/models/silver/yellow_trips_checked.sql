with trips as (

    select * from {{ ref('stg_yellow_trips') }}

),

metrics as (

    select
        *,
        datediff('second', pickup_at, dropoff_at) as duration_seconds
    from trips

),

with_speed as (

    select
        *,
        case
            when duration_seconds > 0
            then trip_distance / (duration_seconds / 3600.0)
        end as speed_mph
    from metrics

),

with_flags as (

    select
        *,
        date_trunc('month', pickup_at)::date != source_month
            as flag_month_mismatch,
        speed_mph > 60 and speed_mph <= 100
            as flag_speed_high,
        (trip_distance = 0 and pickup_location_id != dropoff_location_id)
            or duration_seconds = 0
            as flag_zero_trip,
        (total_amount < 0 and coalesce(payment_type, -1) not in (3, 4))
            or (fare_amount < 0 and total_amount >= 0)
            as flag_negative_amount,
        total_amount = 0 and coalesce(payment_type, -1) not in (3, 4)
            as flag_zero_total
    from with_speed

)

select
    *,
    case
        when year(pickup_at) not in (2023, 2024)
            then 'R1_annee_hors_plage'
        when duration_seconds < 0
          or (duration_seconds = 0 and trip_distance > 0)
            then 'R3_duree_invalide'
        when speed_mph > 100
            then 'R4_vitesse_impossible'
    end as reject_reason
from with_flags