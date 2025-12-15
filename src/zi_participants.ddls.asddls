@EndUserText.label: 'Participants Interface View'
@AccessControl.authorizationCheck: #CHECK
define root view entity ZI_PARTICIPANTS
  as select from zparticipant_06
{
  key participant_uuid as ParticipantUuid,
      participant_id as ParticipantId,
      first_name as FirstName,
      last_name as LastName,
      email as Email,
      phone as Phone,
      created_by as CreatedBy,
      created_at as CreatedAt,
      last_changed_by as LastChangedBy,
      last_changed_at as LastChangedAt
}
