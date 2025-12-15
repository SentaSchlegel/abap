@EndUserText.label: 'Events Projection View'
@AccessControl.authorizationCheck: #CHECK
@Search.searchable: true 
@UI: { 
  headerInfo: {
    typeName: 'Event',
    typeNamePlural: 'Events',
    title: { type: #STANDARD, value: 'Title' }
  }
}
define root view entity ZC_EVENTS
  provider contract transactional_query
  as projection on ZI_EVENTS
{
  key EventUuid,
  
  // ANFORDERUNG 1: TABELLENANSICHT (6 Pflichtspalten)
  // EventId
  @UI.selectionField: [{ position: 10 }]
  @UI.lineItem:       [{ position: 10, label: 'Event ID' }]
  @UI.identification: [{ position: 10 }]
  EventId,
  
  // Title
  @UI.lineItem:       [{ position: 20 }]
  @UI.identification: [{ position: 20 }]
  Title,
  
  // Location
  @Search.defaultSearchElement: true
  @Search.fuzzinessThreshold: 0.7
  @UI.lineItem:       [{ position: 30 }]
  @UI.identification: [{ position: 30 }]
  Location,
  
  // StartDate
  @UI.selectionField: [{ position: 20 }]
  @UI.lineItem:       [{ position: 40 }]
  @UI.identification: [{ position: 40 }]
  StartDate,
  
  // EndDate
  @UI.lineItem:       [{ position: 50 }]
  @UI.identification: [{ position: 50 }]
  EndDate,
  
  // StatusText (HIER explizit als Feld aufnehmen)
  @UI.lineItem:       [{ position: 60 }]
  @UI.identification: [{ position: 70 }]
  StatusText,  // ← Dieses Feld muss hier stehen!
  
  // Weitere Felder...
  @UI.hidden: true
  MaxParticipants,
  
  @UI.hidden: true
  Description,
  
  @UI.hidden: true
  Status,
  
  
  @UI.hidden: true
  CreatedBy,
  
  @UI.hidden: true
  CreatedAt,
  
  @UI.hidden: true
  LastChangedBy,
  
  @UI.hidden: true
  LastChangedAt
}
