select
    md5(source_file || '-' || source_row_number::varchar) as trip_id,

    to_number(to_char(pickup_at, 'YYYYMMDD')) as pickup_date_id,
    hour(pickup_at)                           as pickup_hour_id,
    pickup_location_id                        as pickup_zone_id,
    dropoff_location_id                       as dropoff_zone_id,

    pickup_at,
    dropoff_at,
    vendor_id,
    payment_type,
    rate_code_id,
    passenger_count,

    trip_distance,
    duration_seconds,
    speed_mph,

    fare_amount,
    extra,
    mta_tax,
    tip_amount,
    tolls_amount,
    improvement_surcharge,
    congestion_surcharge,
    airport_fee,
    total_amount,

    flag_month_mismatch,
    flag_speed_high,
    flag_zero_trip,
    flag_negative_amount,
    flag_zero_total,

    source_file,
    source_row_number
from {{ ref('yellow_trips') }}