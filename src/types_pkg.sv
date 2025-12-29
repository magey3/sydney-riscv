package types_pkg;
  typedef logic [31:0] u32;
  typedef logic [15:0] u16;
  typedef logic [7:0] u8;
  typedef logic [4:0] reg_index;

  typedef enum {
    CPU_FETCH   = 0,
    CPU_EXECUTE = 1,
    CPU_MEMORY  = 2
  } cpu_state_e;

endpackage
