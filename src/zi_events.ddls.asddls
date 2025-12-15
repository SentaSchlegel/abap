@EndUserText.label: 'Events Interface View'

@AccessControl.authorizationCheck: #CHECK

define root view entity ZI_EVENTS

as select from zevent_06

association [0..*] to ZI_REGISTRATIONS as _Registrations on $projection.EventUuid = _Registrations.EventUuid

{

key event_uuid as EventUuid,

event_id as EventId,

title as Title,

location as Location,

start_date as StartDate,

end_date as EndDate,

max_participants as MaxParticipants,

status as Status,

case status

when 'P' then 'Planned'

when 'O' then 'Open'

when 'C' then 'Closed'

else 'Unknown'

end as StatusText,

description as Description,

created_by as CreatedBy,

created_at as CreatedAt,

last_changed_by as LastChangedBy,

last_changed_at as LastChangedAt,

// Assoziationen

_Registrations

} 
