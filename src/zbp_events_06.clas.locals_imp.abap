CLASS lhc_events DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS:
      determineEventId FOR DETERMINE ON MODIFY
        IMPORTING keys FOR Events~determineEventId,

      determineInitialStatus FOR DETERMINE ON MODIFY
        IMPORTING keys FOR Events~determineInitialStatus,

      calculateStatusText FOR DETERMINE ON MODIFY
        IMPORTING keys FOR Events~calculateStatusText,  " ← KORRIGIERT!

      validateDates FOR VALIDATE ON SAVE
        IMPORTING keys FOR Events~validateDates,

      openEvent FOR MODIFY
        IMPORTING keys FOR ACTION Events~openEvent
        RESULT result,

      closeEvent FOR MODIFY
        IMPORTING keys FOR ACTION Events~closeEvent
        RESULT result,

      get_instance_features FOR INSTANCE FEATURES
        IMPORTING keys REQUEST requested_features FOR Events
        RESULT result.
ENDCLASS.

CLASS lhc_events IMPLEMENTATION.

  METHOD determineeventid.
    DATA events_update TYPE TABLE FOR UPDATE zi_events.

    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        FIELDS ( EventId )
        WITH CORRESPONDING #( keys )
      RESULT DATA(events).

    LOOP AT events INTO DATA(event) WHERE EventId IS INITIAL.
      SELECT MAX( event_id ) FROM zevent_06 INTO @DATA(lv_max_id).
      IF lv_max_id IS INITIAL.
        lv_max_id = '00000'.
      ENDIF.

      lv_max_id = lv_max_id + 1.
      DATA(lv_new_id) = |{ lv_max_id ALIGN = LEFT WIDTH = 5 PAD = '0' }|.

      APPEND VALUE #( %tky     = event-%tky
                      EventId  = lv_new_id ) TO events_update.
    ENDLOOP.

    IF events_update IS NOT INITIAL.
      MODIFY ENTITIES OF zi_events IN LOCAL MODE
        ENTITY Events
          UPDATE FIELDS ( EventId ) WITH events_update
        REPORTED DATA(lt_reported)
        FAILED DATA(lt_failed).
    ENDIF.
  ENDMETHOD.  " ← WICHTIG!

  METHOD determineinitialstatus.
    DATA events_update TYPE TABLE FOR UPDATE zi_events.

    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(events).

    LOOP AT events INTO DATA(event) WHERE Status IS INITIAL.
      APPEND VALUE #( %tky   = event-%tky
                      Status = 'P' ) TO events_update.
    ENDLOOP.

    IF events_update IS NOT INITIAL.
      MODIFY ENTITIES OF zi_events IN LOCAL MODE
        ENTITY Events
          UPDATE FIELDS ( Status ) WITH events_update
        REPORTED DATA(lt_reported)
        FAILED DATA(lt_failed).
    ENDIF.
  ENDMETHOD.  " ← WICHTIG!

  METHOD calculateStatusText.
    " 1. Lese die Event-Daten (Status)
    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(lt_events_read).

    DATA lt_update_events TYPE TABLE FOR UPDATE zi_events.

    " 2. Berechne den StatusText basierend auf dem Status-Feld
    LOOP AT lt_events_read INTO DATA(event).
      DATA(lv_status_text) = SWITCH #( event-Status
        WHEN 'P' THEN 'Planned'
        WHEN 'O' THEN 'Open'
        WHEN 'C' THEN 'Closed'
        ELSE ''  " Falls der Status unbekannt ist
      ).

      " 3. Füge die Änderung zum Update-Table hinzu
      APPEND VALUE #( %tky       = event-%tky
                      StatusText = lv_status_text
                    ) TO lt_update_events.
    ENDLOOP.

    " 4. Schreibe die berechneten Werte zurück
    IF lt_update_events IS NOT INITIAL.
      MODIFY ENTITIES OF zi_events IN LOCAL MODE
        ENTITY Events
          UPDATE FIELDS ( StatusText )
          WITH lt_update_events
        REPORTED DATA(lt_reported)
        FAILED DATA(lt_failed).
    ENDIF.
  ENDMETHOD.  " ← WICHTIG!

  METHOD validateDates.
  READ ENTITIES OF zi_events IN LOCAL MODE
    ENTITY Events
      FIELDS ( StartDate EndDate )
      WITH CORRESPONDING #( keys )
    RESULT DATA(events).

  LOOP AT events INTO DATA(event).
    " 1. Prüfung: Startdatum nicht in Vergangenheit
    IF event-StartDate < cl_abap_context_info=>get_system_date( ).
      APPEND VALUE #( %tky = event-%tky ) TO failed-events.
      APPEND VALUE #(
        %tky               = event-%tky
        %state_area        = 'VALIDATE_DATES'
        %element-StartDate = if_abap_behv=>mk-on ) TO reported-events.
    ENDIF.

    " 2. Prüfung: Enddatum nicht vor Startdatum
    IF event-EndDate < event-StartDate.
      APPEND VALUE #( %tky = event-%tky ) TO failed-events.
      APPEND VALUE #(
        %tky             = event-%tky
        %state_area      = 'VALIDATE_DATES'
        %element-EndDate = if_abap_behv=>mk-on ) TO reported-events.
    ENDIF.
  ENDLOOP.
ENDMETHOD.

  METHOD openevent.
    MODIFY ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky   = key-%tky
                                        Status = 'O' ) )
      REPORTED DATA(lt_reported_upd)
      FAILED DATA(lt_failed_upd).

    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(events).

    result = VALUE #( FOR event IN events ( %tky   = event-%tky
                                            %param = event ) ).
  ENDMETHOD.  " ← WICHTIG!

  METHOD closeevent.
    MODIFY ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        UPDATE FIELDS ( Status )
        WITH VALUE #( FOR key IN keys ( %tky   = key-%tky
                                        Status = 'C' ) )
      REPORTED DATA(lt_reported_upd)
      FAILED DATA(lt_failed_upd).

    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(events).

    result = VALUE #( FOR event IN events ( %tky   = event-%tky
                                            %param = event ) ).
  ENDMETHOD.  " ← WICHTIG!

  METHOD get_instance_features.
    READ ENTITIES OF zi_events IN LOCAL MODE
      ENTITY Events
        FIELDS ( Status )
        WITH CORRESPONDING #( keys )
      RESULT DATA(events).

    result = VALUE #(
      FOR event IN events
      ( %tky = event-%tky
        %action-openEvent =
          COND #( WHEN event-status = 'P'
                  THEN if_abap_behv=>fc-o-enabled
                  ELSE if_abap_behv=>fc-o-disabled )
        %action-closeEvent =
          COND #( WHEN event-status = 'O'
                  THEN if_abap_behv=>fc-o-enabled
                  ELSE if_abap_behv=>fc-o-disabled )
      )
    ).
  ENDMETHOD.  " ← WICHTIG!

ENDCLASS.
