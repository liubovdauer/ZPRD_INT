CLASS lhc_ZR_PRD_PRODUCTS DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS create FOR MODIFY
      IMPORTING entities FOR CREATE Products.

    METHODS update FOR MODIFY
      IMPORTING entities FOR UPDATE Products.

    METHODS delete FOR MODIFY
      IMPORTING keys FOR DELETE Products.

    METHODS read FOR READ
      IMPORTING keys FOR READ Products RESULT result.

    METHODS refreshproducts FOR MODIFY
      IMPORTING keys FOR ACTION Products~refreshproducts.


ENDCLASS.

CLASS lhc_ZR_PRD_PRODUCTS IMPLEMENTATION.

  METHOD create.

  LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      GET TIME STAMP FIELD DATA(lv_ts).

      DATA ls_db TYPE zprd_products.
      ls_db-client                = sy-mandt.
      ls_db-product_id            = <entity>-ProductID.
      ls_db-title                 = <entity>-Title.
      ls_db-price                 = <entity>-Price.
      ls_db-currency_code         = <entity>-CurrencyCode.
      ls_db-category              = <entity>-Category.
      ls_db-image_url             = <entity>-ImageUrl.
      ls_db-created_by            = sy-uname.
      ls_db-created_at            = lv_ts.
      ls_db-last_changed_by       = sy-uname.
      ls_db-last_changed_at       = lv_ts.
      ls_db-local_last_changed_at = lv_ts.

      INSERT zprd_products FROM @ls_db.
      IF sy-subrc = 0.
        APPEND VALUE #( %cid      = <entity>-%cid
                        ProductID = <entity>-ProductID )
          TO mapped-products.
      ELSE.
        APPEND VALUE #( %cid        = <entity>-%cid
                        %fail-cause = if_abap_behv=>cause-unspecific )
          TO failed-products.
      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD update.

  LOOP AT entities ASSIGNING FIELD-SYMBOL(<entity>).
      GET TIME STAMP FIELD DATA(lv_ts).

      UPDATE zprd_products
        SET title                 = @<entity>-Title,
            price                 = @<entity>-Price,
            currency_code         = @<entity>-CurrencyCode,
            category              = @<entity>-Category,
            image_url             = @<entity>-ImageUrl,
            last_changed_by       = @sy-uname,
            last_changed_at       = @lv_ts,
            local_last_changed_at = @lv_ts
        WHERE product_id = @<entity>-ProductID.

      IF sy-subrc <> 0.
        APPEND VALUE #( ProductID   = <entity>-ProductID
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-products.
      ENDIF.
    ENDLOOP.


  ENDMETHOD.

  METHOD delete.

  LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      DELETE FROM zprd_products
        WHERE product_id = @<key>-ProductID.

      IF sy-subrc <> 0.
        APPEND VALUE #( ProductID   = <key>-ProductID
                        %fail-cause = if_abap_behv=>cause-not_found )
          TO failed-products.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD read.

  LOOP AT keys ASSIGNING FIELD-SYMBOL(<key>).
      SELECT SINGLE * FROM zprd_products
        WHERE product_id = @<key>-ProductID
        INTO @DATA(ls_db).

      IF sy-subrc = 0.
        APPEND VALUE #(
          ProductID          = ls_db-product_id
          Title              = ls_db-title
          Price              = ls_db-price
          CurrencyCode       = ls_db-currency_code
          Category           = ls_db-category
          ImageUrl           = ls_db-image_url
          CreatedBy          = ls_db-created_by
          CreatedAt          = ls_db-created_at
          LastChangedBy      = ls_db-last_changed_by
          LastChangedAt      = ls_db-last_changed_at
          LocalLastChangedAt = ls_db-local_last_changed_at
        ) TO result.
      ELSE.
        APPEND VALUE #( %key-ProductID = <key>-ProductID
                        %fail-cause    = if_abap_behv=>cause-not_found )
          TO failed-products.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD refreshproducts.

  DATA lt_products TYPE zprd_cl_api_client=>tt_products.
    lt_products = VALUE #(
      ( product_id = '001' title = 'Test Product 3' price = '70.00'
        currency_code = 'EUR' category = 'Test' image_url = '' )
      ( product_id = '112' title = 'Test Product 4' price = '80.00'
        currency_code = 'EUR' category = 'Test' image_url = '' )
    ).

     " 1. Daten von API holen


*  DATA lt_products TYPE zprd_cl_api_client=>tt_products.
*  lt_products = zprd_cl_api_client=>get_products( ).


    IF lt_products IS INITIAL.
      RETURN.
    ENDIF.

    GET TIME STAMP FIELD DATA(lv_ts).

    " 1. Alles löschen
    DELETE FROM zprd_products.

    " 2. Neu einfügen
    DATA ls_db TYPE zprd_products.

    LOOP AT lt_products ASSIGNING FIELD-SYMBOL(<prod>).
      CLEAR ls_db.
      ls_db-client                = sy-mandt.
      ls_db-product_id            = <prod>-product_id.
      ls_db-title                 = <prod>-title.
      ls_db-price                 = <prod>-price.
      ls_db-currency_code         = COND #( WHEN <prod>-currency_code IS NOT INITIAL
                                            THEN <prod>-currency_code
                                            ELSE 'USD' ).
      ls_db-category              = <prod>-category.
      ls_db-image_url             = <prod>-image_url.
      ls_db-created_by            = sy-uname.
      ls_db-created_at            = lv_ts.
      ls_db-last_changed_by       = sy-uname.
      ls_db-last_changed_at       = lv_ts.
      ls_db-local_last_changed_at = lv_ts.
      INSERT zprd_products FROM @ls_db.
    ENDLOOP.

  ENDMETHOD.


ENDCLASS.

CLASS lsc_ZR_PRD_PRODUCTS DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.

    METHODS finalize REDEFINITION.

    METHODS check_before_save REDEFINITION.

    METHODS save REDEFINITION.

    METHODS cleanup REDEFINITION.

    METHODS cleanup_finalize REDEFINITION.

ENDCLASS.

CLASS lsc_ZR_PRD_PRODUCTS IMPLEMENTATION.

  METHOD finalize.
  ENDMETHOD.

  METHOD check_before_save.
  ENDMETHOD.

  METHOD save.




  ENDMETHOD.


  METHOD cleanup.
  ENDMETHOD.

  METHOD cleanup_finalize.
  ENDMETHOD.

ENDCLASS.
