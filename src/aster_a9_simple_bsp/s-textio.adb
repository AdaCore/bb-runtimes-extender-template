with Interfaces; use Interfaces;

package body System.Text_IO is
   UART_Base : constant := 16#E000_1000#;

   Control : Unsigned_32
     with Address => UART_Base, Import, Volatile;
   Status  : Unsigned_32
     with Address => UART_Base + 16#2C#, Import, Volatile;
   FIFO    : Unsigned_32
     with Address => UART_Base + 16#30#, Import, Volatile;

   Enable_Rx_Tx  : constant Unsigned_32 := 16#14#;
   Disable_Rx_Tx : constant Unsigned_32 := 16#28#;
   Rx_Empty      : constant Unsigned_32 := 16#02#;
   Tx_Full       : constant Unsigned_32 := 16#10#;

   procedure Initialize is
   begin
      Control := (Control and not Disable_Rx_Tx) or Enable_Rx_Tx;
      Initialized := True;
   end Initialize;

   function Is_Tx_Ready return Boolean is ((Status and Tx_Full) = 0);

   procedure Put (C : Character) is
   begin
      FIFO := Character'Pos (C);
   end Put;

   function Use_Cr_Lf_For_New_Line return Boolean is (True);

   function Is_Rx_Ready return Boolean is ((Status and Rx_Empty) = 0);

   function Get return Character is (Character'Val (FIFO and 16#FF#));
end System.Text_IO;
