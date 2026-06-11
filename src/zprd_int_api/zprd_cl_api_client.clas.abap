CLASS zprd_cl_api_client DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    TYPES: BEGIN OF ty_product,
             product_id    TYPE zprd_de_productid,
             title         TYPE zprd_de_title,
             price         TYPE zprd_de_price,
             currency_code TYPE c LENGTH 5,
             category      TYPE zprd_de_category,
             image_url     TYPE zprd_de_imageurl,
           END OF ty_product.

    TYPES tt_products TYPE STANDARD TABLE OF ty_product WITH EMPTY KEY.

    CLASS-METHODS get_products
      RETURNING VALUE(rt_products) TYPE tt_products.

  PROTECTED SECTION.
  PRIVATE SECTION.
    CLASS-METHODS call_api
      RETURNING VALUE(rv_json) TYPE string.
ENDCLASS.



CLASS zprd_cl_api_client IMPLEMENTATION.
  METHOD get_products.

    DATA(json) = call_api( ).

    " JSON → ABAP
    /ui2/cl_json=>deserialize(
      EXPORTING json = json
      CHANGING  data = rt_products
    ).

  ENDMETHOD.

  METHOD call_api.

    TRY.

        " 1. Destination laden
        DATA(lo_dest) = cl_http_destination_provider=>create_by_cloud_destination(
                          i_name       = 'ZPRD_API_MGMT'
                          i_authn_mode = if_a4c_cp_service=>service_specific ).

        " 2. HTTP Client erzeugen
        DATA(lo_client) = cl_web_http_client_manager=>create_by_http_destination( lo_dest ).

        " 3. Request-Objekt (ABAP Cloud API!)
        DATA(lo_request) = lo_client->get_http_request( ).

        lo_request->set_header_field(
          i_name  = 'Accept'
          i_value = 'application/json'
        ).

        " 4. Request ausführen (GET ist Default)
        DATA(lo_response) = lo_client->execute( if_web_http_client=>get ).

        DATA(ls_status) = lo_response->get_status( ).

        " HTTP Fehler behandeln
        IF ls_status-code BETWEEN 200 AND 299.
        " 5. JSON zurückgeben
            rv_json = lo_response->get_text( ).
          ELSE.
          RETURN.

        ENDIF.

      CATCH cx_root INTO DATA(lx_error).

        RETURN.


    ENDTRY.

  ENDMETHOD.

ENDCLASS.
