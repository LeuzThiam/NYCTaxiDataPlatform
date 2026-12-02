select *
from {{ ref('yellow_trips_checked') }}
where reject_reason is not null