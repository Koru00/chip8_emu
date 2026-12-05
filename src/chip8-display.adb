with Ada.Text_IO;
with Ada.Characters.Latin_1;

package body Chip8.Display is
   procedure Clear (Disp : out Display_Type) is
   begin
      Disp.Pixels := (others => (others => False));
      Disp.Needs_Redraw := True;
   end Clear;

   procedure Draw_Sprite
     (Disp        : in out Display_Type;
      X           : Byte;
      Y           : Byte;
      Sprite_Data : Byte_Array;
      Collision   : out Boolean)
   is
      Target_X : X_Coord;
      Target_Y : Y_Coord;
   begin
      Collision := False;

      for Row_Idx in Sprite_Data'First .. Sprite_Data'Length - 1 loop
         declare
            Row_Offset : Natural := Sprite_Data'First + Row_Idx;
         begin
            for Col_Idx in 0 .. 7 loop
               declare
                  pixel : Byte :=
                    Shift_Right (Sprite_Data (Row_Idx), 7 - Col_Idx) and 1;
               begin
                  if pixel = 1 then
                     Target_X :=
                       X_Coord ((Natural (X) + Col_Idx) mod Screen_Width);
                     Target_Y :=
                       Y_Coord ((Natural (Y) + Row_Offset) mod Screen_Height);

                     if (Disp.Pixels (Target_Y, Target_X)) then
                        Collision := True;
                     end if;

                     Disp.Pixels (Target_Y, Target_X) :=
                       not Disp.Pixels (Target_Y, Target_X);
                  end if;
               end;
            end loop;
         end;
      end loop;

      Disp.Needs_Redraw := True;
   end Draw_Sprite;

   procedure Render (Disp : in out Display_Type) is
      Line_Buffer : String (1 .. 128);
      Last        : Natural;
   begin
      if not Disp.Needs_Redraw then
         return;
      end if;
      Ada.Text_IO.Put (Ada.Characters.Latin_1.ESC & "[H");
      Ada.Text_IO.Put (Ada.Characters.Latin_1.ESC & "[?25l");

      for Y in Y_Coord loop
         Last := 0;

         for X in X_Coord loop
            if Disp.Pixels (Y, X) then
               Line_Buffer (Last + 1 .. Last + 2) := "##";
            else
               Line_Buffer (Last + 1 .. Last + 2) := "  ";
            end if;
            Last := Last + 2;
         end loop;

         Ada.Text_IO.Put_Line (Line_Buffer);
      end loop;

      Disp.Needs_Redraw := False;
   end Render;
end Chip8.Display;
