with Interfaces; use Interfaces;

package Chip8.Types is
   type Byte is new Interfaces.Unsigned_8;
   type Word is new Interfaces.Unsigned_16;

   type Address is range 16#000# .. 16#FFF#; -- Up to 4096 bytes
   type Register_Index is range 0 .. 15; -- For registers V0 to VF
   type Stack_Index is range 0 .. 15; -- Six levels of call nesting
   type Key_Index is range 16#0# .. 16#F#; -- 16-key hexadecimal keypad

   Screen_Width  : constant Integer := 64;
   Screen_Height : constant Integer := 32;
   type X_Coord is range 0 .. 63;
   type Y_Coord is range 0 .. 31;

   type Byte_Array is array (Natural range <>) of Byte;
private
end Chip8.Types;
