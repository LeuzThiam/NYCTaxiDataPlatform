select * exclude (reject_reason)
from {{ ref('yellow_trips_checked') }}
where reject_reason is null