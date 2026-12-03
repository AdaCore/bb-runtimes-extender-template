package body System.Text_IO is

   procedure Initialize is
   begin
      raise Program_Error;
   end Initialize;

   function Is_Tx_Ready return Boolean is (raise Program_Error);

   procedure Put (C : Character) is
      pragma Unreferenced (C);
   begin
      raise Program_Error;
   end Put;

   function Use_Cr_Lf_For_New_Line return Boolean is (raise Program_Error);

   function Is_Rx_Ready return Boolean is (raise Program_Error);

   function Get return Character is (raise Program_Error);

end System.Text_IO;
