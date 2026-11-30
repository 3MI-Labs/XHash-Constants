import math
from hashlib import shake_256

class ExampleClass:
    def __init__(self, p, Fp, m, capacity, N):
        self.p = p
        self.Fp = Fp
        self.m = m
        self.capacity = capacity
        self.N = N+3+1        ### addisition of 3 is because of two steps in a round and addition of 1 is because of last MC step
    
    def _get_round_constants(self):
        bytes_per_int = math.ceil(len(bin(self.p)[2:]) / 8) + 1
        num_bytes = bytes_per_int * 3 * self.m * self.N
        seed_string = f"XHash12-Goldilocks({self.p},{self.m},{self.capacity})"    ### put XHash8-Goldilocks for XHash8 permutation, put XHash16-M31 for XHash16 permutation, put XHash24-M31 for XHash24 permutation
        byte_string = shake_256(bytes(seed_string, "ascii")).digest(num_bytes)
        round_constants = []
        for i in range(self.m * self.N):
            chunk = byte_string[bytes_per_int * i : bytes_per_int * (i + 1)]
            integer = sum((256**j) * chunk[j] for j in range(len(chunk)))
            round_constants.append(self.Fp(integer))
        return round_constants

if __name__ == "__main__":
    ### Goldilocks prime field
    p = 2^64 - 2^32 + 1        
    Fp = lambda x: x % p  # or GF(p)
    m = 12    #8
    capacity = 4
    N = 6  

    ### M31 prime field
    #p = 2^31-1  
    #Fp = lambda x: x % p  # Fp is the field of integers modulo p
    #m = 24    #16
    #capacity = 8  
    #N = 6

    example_instance = ExampleClass(p, Fp, m, capacity, N)
    round_constants = example_instance._get_round_constants()

    # Standard hex
    hex_constants = [hex(int(c)) for c in round_constants]

    # Zero-padded hex (16 hex digits for 64-bit p)
    hex_width = ceil(p.nbits() / 4)
    padded_hex_constants = [f"0x{int(c):0{hex_width}x}" for c in round_constants]

    print("Decimal:", round_constants)
    print("Hex:", hex_constants)
    print("Padded Hex:", padded_hex_constants)
