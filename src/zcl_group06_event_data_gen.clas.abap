CLASS zcl_group06_event_data_gen DEFINITION

  PUBLIC

  FINAL

  CREATE PUBLIC.



  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun.

ENDCLASS.







CLASS ZCL_GROUP06_EVENT_DATA_GEN IMPLEMENTATION.





  METHOD if_oo_adt_classrun~main.



    DATA: lt_events        TYPE TABLE OF zevent_06,

          lt_participants  TYPE TABLE OF zparticipant_06,

          lt_registrations TYPE TABLE OF zregistration_06,

          ls_event         TYPE zevent_06,

          ls_participant   TYPE zparticipant_06,

          ls_registration  TYPE zregistration_06.



    "--------------------------------------------------------

    " 1 Alte Daten löschen

    "--------------------------------------------------------

    DELETE FROM zregistration_06.

    DELETE FROM zevent_06.

    DELETE FROM zparticipant_06.

    COMMIT WORK.

    out->write( |Vorherige Testdaten gelöscht.| ).



    "--------------------------------------------------------

    " 2 Teilnehmer anlegen (5 bayerische Personen)

    "--------------------------------------------------------

    TYPES char50 TYPE c LENGTH 50.



    DATA: lt_firstnames TYPE STANDARD TABLE OF char50 WITH DEFAULT KEY,

          lt_lastnames  TYPE STANDARD TABLE OF char50 WITH DEFAULT KEY.



    lt_firstnames = VALUE #( ( 'Theresa' ) ( 'Andreas' ) ( 'Katharina' ) ( 'Josef' ) ( 'Lena' ) ).

    lt_lastnames  = VALUE #( ( 'Maier' ) ( 'Huber' ) ( 'Bauer' ) ( 'Schmidt' ) ( 'Lehner' ) ).





    DATA(lv_index) = 0.



    LOOP AT lt_firstnames ASSIGNING FIELD-SYMBOL(<fn>).

      lv_index += 1.

      READ TABLE lt_lastnames ASSIGNING FIELD-SYMBOL(<ln>) INDEX lv_index.



      ls_participant-client           = sy-mandt.

      ls_participant-participant_uuid = cl_system_uuid=>create_uuid_x16_static( ).

      ls_participant-participant_id   = lv_index.

      ls_participant-first_name       = <fn>.

      ls_participant-last_name        = <ln>.

      ls_participant-email            = |{ to_lower( <fn> ) }.{ to_lower( <ln> ) }@mail.de|.

      ls_participant-phone            = |089-55{ lv_index }400{ lv_index }|.

      ls_participant-created_by       = sy-uname.

      GET TIME STAMP FIELD ls_participant-created_at.

      ls_participant-last_changed_by  = sy-uname.

      GET TIME STAMP FIELD ls_participant-last_changed_at.



      APPEND ls_participant TO lt_participants.

    ENDLOOP.



    INSERT zparticipant_06 FROM TABLE @lt_participants.

    out->write( |Teilnehmer angelegt: { lines( lt_participants ) }| ).



   "--------------------------------------------------------

    " 3 Veranstaltungen anlegen (5 Events)

    "--------------------------------------------------------

    TYPES char100 TYPE c LENGTH 100.



    DATA: lt_titles    TYPE STANDARD TABLE OF char100 WITH DEFAULT KEY,

          lt_locations TYPE STANDARD TABLE OF char100 WITH DEFAULT KEY.



    lt_titles = VALUE #(

      ( 'Münchner Sommernacht 2025' )

      ( 'Augsburger Kulturwoche' )

      ( 'Regensburger Musikfestival' )

      ( 'Nürnberger Stadtlauf' )

      ( 'Passauer Weihnachtsmarkt' )

    ).



    lt_locations = VALUE #(

      ( 'München' )

      ( 'Augsburg' )

      ( 'Regensburg' )

      ( 'Nürnberg' )

      ( 'Passau' )

    ).



    lv_index = 0.



    LOOP AT lt_titles ASSIGNING FIELD-SYMBOL(<title>).

      lv_index += 1.

      READ TABLE lt_locations ASSIGNING FIELD-SYMBOL(<loc>) INDEX lv_index.



      CLEAR ls_event.

      ls_event-client     = sy-mandt.

      ls_event-event_uuid = cl_system_uuid=>create_uuid_x16_static( ).

      ls_event-event_id   = lv_index.

      ls_event-title      = <title>.

      ls_event-location   = <loc>.



      CASE lv_index.

        WHEN 1. " 1 Tag (gleiches Datum)

          ls_event-start_date = sy-datum + 2.

          ls_event-end_date   = ls_event-start_date.



        WHEN 2. " 1 Woche

          ls_event-start_date = sy-datum + 4.

          ls_event-end_date   = ls_event-start_date + 7.



        WHEN 3. " 12 Tage

          ls_event-start_date = sy-datum + 6.

          ls_event-end_date   = ls_event-start_date + 12.



        WHEN 4. " Überlappt mit Event 3

          ls_event-start_date = sy-datum + 10.

          ls_event-end_date   = ls_event-start_date + 3.



        WHEN 5. " Zukunft (in 500 Tagen)

          ls_event-start_date = sy-datum + 500.

          ls_event-end_date   = ls_event-start_date + 2.

      ENDCASE.



      ls_event-max_participants = 200.

      ls_event-status           = 'P'.  " Planned

      ls_event-description      = |{ <title> } in { <loc> }: ein Highlight für alle Kultur- und Musikfreunde.|.

      ls_event-created_by       = sy-uname.

      GET TIME STAMP FIELD ls_event-created_at.

      ls_event-last_changed_by  = sy-uname.

      GET TIME STAMP FIELD ls_event-last_changed_at.



      APPEND ls_event TO lt_events.

    ENDLOOP.



    INSERT zevent_06 FROM TABLE @lt_events.

    out->write( |Veranstaltungen angelegt: { lines( lt_events ) }| ).





    "--------------------------------------------------------

    " 4 Registrierungen (Teilnehmer ↔ Events)

    "--------------------------------------------------------

    DATA(lv_reg_index) = 0.

    DATA(lv_p_index) = 0.



    LOOP AT lt_participants ASSIGNING FIELD-SYMBOL(<p>).

      lv_p_index += 1.



      CASE lv_p_index.



        WHEN 1. " Theresa Maier → 3 Events

          DO 3 TIMES.

            lv_reg_index += 1.

            READ TABLE lt_events ASSIGNING FIELD-SYMBOL(<e>) INDEX sy-index.

            IF sy-subrc = 0.

              ls_registration-client            = sy-mandt.

              ls_registration-registration_uuid = cl_system_uuid=>create_uuid_x16_static( ).

              ls_registration-registration_id   = lv_reg_index.

              ls_registration-event_uuid        = <e>-event_uuid.

              ls_registration-participant_uuid  = <p>-participant_uuid.

              ls_registration-status            = 'N'.

              ls_registration-remarks           = |{ <p>-first_name } { <p>-last_name } nimmt an "{ <e>-title }" teil.|.

              ls_registration-created_by        = sy-uname.

              GET TIME STAMP FIELD ls_registration-created_at.

              ls_registration-last_changed_by   = sy-uname.

              GET TIME STAMP FIELD ls_registration-last_changed_at.

              APPEND ls_registration TO lt_registrations.

            ENDIF.

          ENDDO.



        WHEN 2. " Andreas Huber → 1 Event

          READ TABLE lt_events ASSIGNING <e> INDEX 2.

          IF sy-subrc = 0.

            lv_reg_index += 1.

            ls_registration-client            = sy-mandt.

            ls_registration-registration_uuid = cl_system_uuid=>create_uuid_x16_static( ).

            ls_registration-registration_id   = lv_reg_index.

            ls_registration-event_uuid        = <e>-event_uuid.

            ls_registration-participant_uuid  = <p>-participant_uuid.

            ls_registration-status            = 'N'.

            ls_registration-remarks           = |{ <p>-first_name } { <p>-last_name } nimmt an "{ <e>-title }" teil.|.

            ls_registration-created_by        = sy-uname.

            GET TIME STAMP FIELD ls_registration-created_at.

            ls_registration-last_changed_by   = sy-uname.

            GET TIME STAMP FIELD ls_registration-last_changed_at.

            APPEND ls_registration TO lt_registrations.

          ENDIF.



        WHEN 3. " Katharina Bauer → keine Events

          CONTINUE.



        WHEN 4. " Josef Schmidt → 2 Events

          DO 2 TIMES.

            lv_reg_index += 1.

            READ TABLE lt_events ASSIGNING <e> INDEX sy-index.

            IF sy-subrc = 0.

              ls_registration-client            = sy-mandt.

              ls_registration-registration_uuid = cl_system_uuid=>create_uuid_x16_static( ).

              ls_registration-registration_id   = lv_reg_index.

              ls_registration-event_uuid        = <e>-event_uuid.

              ls_registration-participant_uuid  = <p>-participant_uuid.

              ls_registration-status            = 'N'.

              ls_registration-remarks           = |{ <p>-first_name } { <p>-last_name } nimmt an "{ <e>-title }" teil.|.

              ls_registration-created_by        = sy-uname.

              GET TIME STAMP FIELD ls_registration-created_at.

              ls_registration-last_changed_by   = sy-uname.

              GET TIME STAMP FIELD ls_registration-last_changed_at.

              APPEND ls_registration TO lt_registrations.

            ENDIF.

          ENDDO.



        WHEN 5. " Lena Lehner → 4 Events

          DO 4 TIMES.

            lv_reg_index += 1.

            READ TABLE lt_events ASSIGNING <e> INDEX sy-index.

            IF sy-subrc = 0.

              ls_registration-client            = sy-mandt.

              ls_registration-registration_uuid = cl_system_uuid=>create_uuid_x16_static( ).

              ls_registration-registration_id   = lv_reg_index.

              ls_registration-event_uuid        = <e>-event_uuid.

              ls_registration-participant_uuid  = <p>-participant_uuid.

              ls_registration-status            = 'N'.

              ls_registration-remarks           = |{ <p>-first_name } { <p>-last_name } nimmt an "{ <e>-title }" teil.|.

              ls_registration-created_by        = sy-uname.

              GET TIME STAMP FIELD ls_registration-created_at.

              ls_registration-last_changed_by   = sy-uname.

              GET TIME STAMP FIELD ls_registration-last_changed_at.

              APPEND ls_registration TO lt_registrations.

            ENDIF.

          ENDDO.



      ENDCASE.



    ENDLOOP.



    INSERT zregistration_06 FROM TABLE @lt_registrations.

    out->write( |Registrierungen angelegt: { lines( lt_registrations ) }| ).





    "--------------------------------------------------------

    " 5 Zusammenfassung

    "--------------------------------------------------------

    out->write( |Testdaten erfolgreich erzeugt: Teilnehmer={ lines( lt_participants ) }, Events={ lines( lt_events ) }, Registrierungen={ lines( lt_registrations ) }.| ).



  ENDMETHOD.

ENDCLASS.
