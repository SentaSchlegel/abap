CLASS zcl_group06_test_simple DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.

ENDCLASS.

CLASS zcl_group06_test_simple IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.

    " EINFACHSTE TEST-AUSGABE
    out->write( '🎉 HALLO WELT!' ).
    out->write( '✅ Die Klasse funktioniert!' ).
    out->write( |System: { sy-sysid }| ).
    out->write( |Benutzer: { sy-uname }| ).

  ENDMETHOD.

ENDCLASS.
