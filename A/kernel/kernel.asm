
kernel/kernel:     file format elf64-littleriscv


Disassembly of section .text:

0000000080000000 <_entry>:
_entry:
        # set up a stack for C.
        # stack0 is declared in start.c,
        # with a 4096-byte stack per CPU.
        # sp = stack0 + ((hartid + 1) * 4096)
        la sp, stack0
    80000000:	00008117          	auipc	sp,0x8
    80000004:	84010113          	addi	sp,sp,-1984 # 80007840 <stack0>
        li a0, 1024*4
    80000008:	6505                	lui	a0,0x1
        csrr a1, mhartid
    8000000a:	f14025f3          	csrr	a1,mhartid
        addi a1, a1, 1
    8000000e:	0585                	addi	a1,a1,1
        mul a0, a0, a1
    80000010:	02b50533          	mul	a0,a0,a1
        add sp, sp, a0
    80000014:	912a                	add	sp,sp,a0
        # jump to start() in start.c
        call start
    80000016:	04e000ef          	jal	80000064 <start>

000000008000001a <spin>:
spin:
        j spin
    8000001a:	a001                	j	8000001a <spin>

000000008000001c <timerinit>:
}

// ask each hart to generate timer interrupts.
void
timerinit()
{
    8000001c:	1141                	addi	sp,sp,-16
    8000001e:	e406                	sd	ra,8(sp)
    80000020:	e022                	sd	s0,0(sp)
    80000022:	0800                	addi	s0,sp,16
#define MIE_STIE (1L << 5)  // supervisor timer
static inline uint64
r_mie()
{
  uint64 x;
  asm volatile("csrr %0, mie" : "=r" (x) );
    80000024:	304027f3          	csrr	a5,mie
  // enable supervisor-mode timer interrupts.
  w_mie(r_mie() | MIE_STIE);
    80000028:	0207e793          	ori	a5,a5,32
}

static inline void 
w_mie(uint64 x)
{
  asm volatile("csrw mie, %0" : : "r" (x));
    8000002c:	30479073          	csrw	mie,a5
static inline uint64
r_menvcfg()
{
  uint64 x;
  // asm volatile("csrr %0, menvcfg" : "=r" (x) );
  asm volatile("csrr %0, 0x30a" : "=r" (x) );
    80000030:	30a027f3          	csrr	a5,0x30a
  
  // enable the sstc extension (i.e. stimecmp).
  w_menvcfg(r_menvcfg() | (1L << 63)); 
    80000034:	577d                	li	a4,-1
    80000036:	177e                	slli	a4,a4,0x3f
    80000038:	8fd9                	or	a5,a5,a4

static inline void 
w_menvcfg(uint64 x)
{
  // asm volatile("csrw menvcfg, %0" : : "r" (x));
  asm volatile("csrw 0x30a, %0" : : "r" (x));
    8000003a:	30a79073          	csrw	0x30a,a5

static inline uint64
r_mcounteren()
{
  uint64 x;
  asm volatile("csrr %0, mcounteren" : "=r" (x) );
    8000003e:	306027f3          	csrr	a5,mcounteren
  
  // allow supervisor to use stimecmp and time.
  w_mcounteren(r_mcounteren() | 2);
    80000042:	0027e793          	ori	a5,a5,2
  asm volatile("csrw mcounteren, %0" : : "r" (x));
    80000046:	30679073          	csrw	mcounteren,a5
// machine-mode cycle counter
static inline uint64
r_time()
{
  uint64 x;
  asm volatile("csrr %0, time" : "=r" (x) );
    8000004a:	c01027f3          	rdtime	a5
  
  // ask for the very first timer interrupt.
  w_stimecmp(r_time() + 1000000);
    8000004e:	000f4737          	lui	a4,0xf4
    80000052:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    80000056:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    80000058:	14d79073          	csrw	stimecmp,a5
}
    8000005c:	60a2                	ld	ra,8(sp)
    8000005e:	6402                	ld	s0,0(sp)
    80000060:	0141                	addi	sp,sp,16
    80000062:	8082                	ret

0000000080000064 <start>:
{
    80000064:	1141                	addi	sp,sp,-16
    80000066:	e406                	sd	ra,8(sp)
    80000068:	e022                	sd	s0,0(sp)
    8000006a:	0800                	addi	s0,sp,16
  asm volatile("csrr %0, mstatus" : "=r" (x) );
    8000006c:	300027f3          	csrr	a5,mstatus
  x &= ~MSTATUS_MPP_MASK;
    80000070:	7779                	lui	a4,0xffffe
    80000072:	7ff70713          	addi	a4,a4,2047 # ffffffffffffe7ff <end+0xffffffff7ffd36b7>
    80000076:	8ff9                	and	a5,a5,a4
  x |= MSTATUS_MPP_S;
    80000078:	6705                	lui	a4,0x1
    8000007a:	80070713          	addi	a4,a4,-2048 # 800 <_entry-0x7ffff800>
    8000007e:	8fd9                	or	a5,a5,a4
  asm volatile("csrw mstatus, %0" : : "r" (x));
    80000080:	30079073          	csrw	mstatus,a5
  asm volatile("csrw mepc, %0" : : "r" (x));
    80000084:	00001797          	auipc	a5,0x1
    80000088:	e2a78793          	addi	a5,a5,-470 # 80000eae <main>
    8000008c:	34179073          	csrw	mepc,a5
  asm volatile("csrw satp, %0" : : "r" (x));
    80000090:	4781                	li	a5,0
    80000092:	18079073          	csrw	satp,a5
  asm volatile("csrw medeleg, %0" : : "r" (x));
    80000096:	67c1                	lui	a5,0x10
    80000098:	17fd                	addi	a5,a5,-1 # ffff <_entry-0x7fff0001>
    8000009a:	30279073          	csrw	medeleg,a5
  asm volatile("csrw mideleg, %0" : : "r" (x));
    8000009e:	30379073          	csrw	mideleg,a5
  asm volatile("csrr %0, sie" : "=r" (x) );
    800000a2:	104027f3          	csrr	a5,sie
  w_sie(r_sie() | SIE_SEIE | SIE_STIE);
    800000a6:	2207e793          	ori	a5,a5,544
  asm volatile("csrw sie, %0" : : "r" (x));
    800000aa:	10479073          	csrw	sie,a5
  asm volatile("csrw pmpaddr0, %0" : : "r" (x));
    800000ae:	57fd                	li	a5,-1
    800000b0:	83a9                	srli	a5,a5,0xa
    800000b2:	3b079073          	csrw	pmpaddr0,a5
  asm volatile("csrw pmpcfg0, %0" : : "r" (x));
    800000b6:	47bd                	li	a5,15
    800000b8:	3a079073          	csrw	pmpcfg0,a5
  timerinit();
    800000bc:	f61ff0ef          	jal	8000001c <timerinit>
  asm volatile("csrr %0, mhartid" : "=r" (x) );
    800000c0:	f14027f3          	csrr	a5,mhartid
  w_tp(id);
    800000c4:	2781                	sext.w	a5,a5
}

static inline void 
w_tp(uint64 x)
{
  asm volatile("mv tp, %0" : : "r" (x));
    800000c6:	823e                	mv	tp,a5
  asm volatile("mret");
    800000c8:	30200073          	mret
}
    800000cc:	60a2                	ld	ra,8(sp)
    800000ce:	6402                	ld	s0,0(sp)
    800000d0:	0141                	addi	sp,sp,16
    800000d2:	8082                	ret

00000000800000d4 <consolewrite>:
//
// user write()s to the console go here.
//
int
consolewrite(int user_src, uint64 src, int n)
{
    800000d4:	7119                	addi	sp,sp,-128
    800000d6:	fc86                	sd	ra,120(sp)
    800000d8:	f8a2                	sd	s0,112(sp)
    800000da:	f4a6                	sd	s1,104(sp)
    800000dc:	0100                	addi	s0,sp,128
  char buf[32];
  int i = 0;

  while(i < n){
    800000de:	06c05b63          	blez	a2,80000154 <consolewrite+0x80>
    800000e2:	f0ca                	sd	s2,96(sp)
    800000e4:	ecce                	sd	s3,88(sp)
    800000e6:	e8d2                	sd	s4,80(sp)
    800000e8:	e4d6                	sd	s5,72(sp)
    800000ea:	e0da                	sd	s6,64(sp)
    800000ec:	fc5e                	sd	s7,56(sp)
    800000ee:	f862                	sd	s8,48(sp)
    800000f0:	f466                	sd	s9,40(sp)
    800000f2:	f06a                	sd	s10,32(sp)
    800000f4:	8b2a                	mv	s6,a0
    800000f6:	8bae                	mv	s7,a1
    800000f8:	8a32                	mv	s4,a2
  int i = 0;
    800000fa:	4481                	li	s1,0
    int nn = sizeof(buf);
    if(nn > n - i)
    800000fc:	02000c93          	li	s9,32
    80000100:	02000d13          	li	s10,32
      nn = n - i;
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000104:	f8040a93          	addi	s5,s0,-128
    80000108:	5c7d                	li	s8,-1
    8000010a:	a025                	j	80000132 <consolewrite+0x5e>
    if(nn > n - i)
    8000010c:	0009099b          	sext.w	s3,s2
    if(either_copyin(buf, user_src, src+i, nn) == -1)
    80000110:	86ce                	mv	a3,s3
    80000112:	01748633          	add	a2,s1,s7
    80000116:	85da                	mv	a1,s6
    80000118:	8556                	mv	a0,s5
    8000011a:	354020ef          	jal	8000246e <either_copyin>
    8000011e:	03850d63          	beq	a0,s8,80000158 <consolewrite+0x84>
      break;
    uartwrite(buf, nn);
    80000122:	85ce                	mv	a1,s3
    80000124:	8556                	mv	a0,s5
    80000126:	7b4000ef          	jal	800008da <uartwrite>
    i += nn;
    8000012a:	009904bb          	addw	s1,s2,s1
  while(i < n){
    8000012e:	0144d963          	bge	s1,s4,80000140 <consolewrite+0x6c>
    if(nn > n - i)
    80000132:	409a07bb          	subw	a5,s4,s1
    80000136:	893e                	mv	s2,a5
    80000138:	fcfcdae3          	bge	s9,a5,8000010c <consolewrite+0x38>
    8000013c:	896a                	mv	s2,s10
    8000013e:	b7f9                	j	8000010c <consolewrite+0x38>
    80000140:	7906                	ld	s2,96(sp)
    80000142:	69e6                	ld	s3,88(sp)
    80000144:	6a46                	ld	s4,80(sp)
    80000146:	6aa6                	ld	s5,72(sp)
    80000148:	6b06                	ld	s6,64(sp)
    8000014a:	7be2                	ld	s7,56(sp)
    8000014c:	7c42                	ld	s8,48(sp)
    8000014e:	7ca2                	ld	s9,40(sp)
    80000150:	7d02                	ld	s10,32(sp)
    80000152:	a821                	j	8000016a <consolewrite+0x96>
  int i = 0;
    80000154:	4481                	li	s1,0
    80000156:	a811                	j	8000016a <consolewrite+0x96>
    80000158:	7906                	ld	s2,96(sp)
    8000015a:	69e6                	ld	s3,88(sp)
    8000015c:	6a46                	ld	s4,80(sp)
    8000015e:	6aa6                	ld	s5,72(sp)
    80000160:	6b06                	ld	s6,64(sp)
    80000162:	7be2                	ld	s7,56(sp)
    80000164:	7c42                	ld	s8,48(sp)
    80000166:	7ca2                	ld	s9,40(sp)
    80000168:	7d02                	ld	s10,32(sp)
  }

  return i;
}
    8000016a:	8526                	mv	a0,s1
    8000016c:	70e6                	ld	ra,120(sp)
    8000016e:	7446                	ld	s0,112(sp)
    80000170:	74a6                	ld	s1,104(sp)
    80000172:	6109                	addi	sp,sp,128
    80000174:	8082                	ret

0000000080000176 <consoleread>:
// user_dist indicates whether dst is a user
// or kernel address.
//
int
consoleread(int user_dst, uint64 dst, int n)
{
    80000176:	711d                	addi	sp,sp,-96
    80000178:	ec86                	sd	ra,88(sp)
    8000017a:	e8a2                	sd	s0,80(sp)
    8000017c:	e4a6                	sd	s1,72(sp)
    8000017e:	e0ca                	sd	s2,64(sp)
    80000180:	fc4e                	sd	s3,56(sp)
    80000182:	f852                	sd	s4,48(sp)
    80000184:	f05a                	sd	s6,32(sp)
    80000186:	ec5e                	sd	s7,24(sp)
    80000188:	1080                	addi	s0,sp,96
    8000018a:	8b2a                	mv	s6,a0
    8000018c:	8a2e                	mv	s4,a1
    8000018e:	89b2                	mv	s3,a2
  uint target;
  int c;
  char cbuf;

  target = n;
    80000190:	8bb2                	mv	s7,a2
  acquire(&cons.lock);
    80000192:	0000f517          	auipc	a0,0xf
    80000196:	6ae50513          	addi	a0,a0,1710 # 8000f840 <cons>
    8000019a:	28f000ef          	jal	80000c28 <acquire>
  while(n > 0){
    // wait until interrupt handler has put some
    // input into cons.buffer.
    while(cons.r == cons.w){
    8000019e:	0000f497          	auipc	s1,0xf
    800001a2:	6a248493          	addi	s1,s1,1698 # 8000f840 <cons>
      if(killed(myproc())){
        release(&cons.lock);
        return -1;
      }
      sleep(&cons.r, &cons.lock);
    800001a6:	0000f917          	auipc	s2,0xf
    800001aa:	73290913          	addi	s2,s2,1842 # 8000f8d8 <cons+0x98>
  while(n > 0){
    800001ae:	0b305b63          	blez	s3,80000264 <consoleread+0xee>
    while(cons.r == cons.w){
    800001b2:	0984a783          	lw	a5,152(s1)
    800001b6:	09c4a703          	lw	a4,156(s1)
    800001ba:	0af71063          	bne	a4,a5,8000025a <consoleread+0xe4>
      if(killed(myproc())){
    800001be:	089010ef          	jal	80001a46 <myproc>
    800001c2:	144020ef          	jal	80002306 <killed>
    800001c6:	e12d                	bnez	a0,80000228 <consoleread+0xb2>
      sleep(&cons.r, &cons.lock);
    800001c8:	85a6                	mv	a1,s1
    800001ca:	854a                	mv	a0,s2
    800001cc:	6ff010ef          	jal	800020ca <sleep>
    while(cons.r == cons.w){
    800001d0:	0984a783          	lw	a5,152(s1)
    800001d4:	09c4a703          	lw	a4,156(s1)
    800001d8:	fef703e3          	beq	a4,a5,800001be <consoleread+0x48>
    800001dc:	f456                	sd	s5,40(sp)
    }

    c = cons.buf[cons.r++ % INPUT_BUF_SIZE];
    800001de:	0000f717          	auipc	a4,0xf
    800001e2:	66270713          	addi	a4,a4,1634 # 8000f840 <cons>
    800001e6:	0017869b          	addiw	a3,a5,1
    800001ea:	08d72c23          	sw	a3,152(a4)
    800001ee:	07f7f693          	andi	a3,a5,127
    800001f2:	9736                	add	a4,a4,a3
    800001f4:	01874703          	lbu	a4,24(a4)
    800001f8:	00070a9b          	sext.w	s5,a4

    if(c == C('D')){  // end-of-file
    800001fc:	4691                	li	a3,4
    800001fe:	04da8663          	beq	s5,a3,8000024a <consoleread+0xd4>
      }
      break;
    }

    // copy the input byte to the user-space buffer.
    cbuf = c;
    80000202:	fae407a3          	sb	a4,-81(s0)
    if(either_copyout(user_dst, dst, &cbuf, 1) == -1)
    80000206:	4685                	li	a3,1
    80000208:	faf40613          	addi	a2,s0,-81
    8000020c:	85d2                	mv	a1,s4
    8000020e:	855a                	mv	a0,s6
    80000210:	214020ef          	jal	80002424 <either_copyout>
    80000214:	57fd                	li	a5,-1
    80000216:	04f50663          	beq	a0,a5,80000262 <consoleread+0xec>
      break;

    dst++;
    8000021a:	0a05                	addi	s4,s4,1
    --n;
    8000021c:	39fd                	addiw	s3,s3,-1

    if(c == '\n'){
    8000021e:	47a9                	li	a5,10
    80000220:	04fa8b63          	beq	s5,a5,80000276 <consoleread+0x100>
    80000224:	7aa2                	ld	s5,40(sp)
    80000226:	b761                	j	800001ae <consoleread+0x38>
        release(&cons.lock);
    80000228:	0000f517          	auipc	a0,0xf
    8000022c:	61850513          	addi	a0,a0,1560 # 8000f840 <cons>
    80000230:	28d000ef          	jal	80000cbc <release>
        return -1;
    80000234:	557d                	li	a0,-1
    }
  }
  release(&cons.lock);

  return target - n;
}
    80000236:	60e6                	ld	ra,88(sp)
    80000238:	6446                	ld	s0,80(sp)
    8000023a:	64a6                	ld	s1,72(sp)
    8000023c:	6906                	ld	s2,64(sp)
    8000023e:	79e2                	ld	s3,56(sp)
    80000240:	7a42                	ld	s4,48(sp)
    80000242:	7b02                	ld	s6,32(sp)
    80000244:	6be2                	ld	s7,24(sp)
    80000246:	6125                	addi	sp,sp,96
    80000248:	8082                	ret
      if(n < target){
    8000024a:	0179fa63          	bgeu	s3,s7,8000025e <consoleread+0xe8>
        cons.r--;
    8000024e:	0000f717          	auipc	a4,0xf
    80000252:	68f72523          	sw	a5,1674(a4) # 8000f8d8 <cons+0x98>
    80000256:	7aa2                	ld	s5,40(sp)
    80000258:	a031                	j	80000264 <consoleread+0xee>
    8000025a:	f456                	sd	s5,40(sp)
    8000025c:	b749                	j	800001de <consoleread+0x68>
    8000025e:	7aa2                	ld	s5,40(sp)
    80000260:	a011                	j	80000264 <consoleread+0xee>
    80000262:	7aa2                	ld	s5,40(sp)
  release(&cons.lock);
    80000264:	0000f517          	auipc	a0,0xf
    80000268:	5dc50513          	addi	a0,a0,1500 # 8000f840 <cons>
    8000026c:	251000ef          	jal	80000cbc <release>
  return target - n;
    80000270:	413b853b          	subw	a0,s7,s3
    80000274:	b7c9                	j	80000236 <consoleread+0xc0>
    80000276:	7aa2                	ld	s5,40(sp)
    80000278:	b7f5                	j	80000264 <consoleread+0xee>

000000008000027a <consputc>:
{
    8000027a:	1141                	addi	sp,sp,-16
    8000027c:	e406                	sd	ra,8(sp)
    8000027e:	e022                	sd	s0,0(sp)
    80000280:	0800                	addi	s0,sp,16
  if(c == BACKSPACE){
    80000282:	10000793          	li	a5,256
    80000286:	00f50863          	beq	a0,a5,80000296 <consputc+0x1c>
    uartputc_sync(c);
    8000028a:	6e4000ef          	jal	8000096e <uartputc_sync>
}
    8000028e:	60a2                	ld	ra,8(sp)
    80000290:	6402                	ld	s0,0(sp)
    80000292:	0141                	addi	sp,sp,16
    80000294:	8082                	ret
    uartputc_sync('\b'); uartputc_sync(' '); uartputc_sync('\b');
    80000296:	4521                	li	a0,8
    80000298:	6d6000ef          	jal	8000096e <uartputc_sync>
    8000029c:	02000513          	li	a0,32
    800002a0:	6ce000ef          	jal	8000096e <uartputc_sync>
    800002a4:	4521                	li	a0,8
    800002a6:	6c8000ef          	jal	8000096e <uartputc_sync>
    800002aa:	b7d5                	j	8000028e <consputc+0x14>

00000000800002ac <consoleintr>:
// do erase/kill processing, append to cons.buf,
// wake up consoleread() if a whole line has arrived.
//
void
consoleintr(int c)
{
    800002ac:	1101                	addi	sp,sp,-32
    800002ae:	ec06                	sd	ra,24(sp)
    800002b0:	e822                	sd	s0,16(sp)
    800002b2:	e426                	sd	s1,8(sp)
    800002b4:	1000                	addi	s0,sp,32
    800002b6:	84aa                	mv	s1,a0
  acquire(&cons.lock);
    800002b8:	0000f517          	auipc	a0,0xf
    800002bc:	58850513          	addi	a0,a0,1416 # 8000f840 <cons>
    800002c0:	169000ef          	jal	80000c28 <acquire>

  switch(c){
    800002c4:	47d5                	li	a5,21
    800002c6:	08f48d63          	beq	s1,a5,80000360 <consoleintr+0xb4>
    800002ca:	0297c563          	blt	a5,s1,800002f4 <consoleintr+0x48>
    800002ce:	47a1                	li	a5,8
    800002d0:	0ef48263          	beq	s1,a5,800003b4 <consoleintr+0x108>
    800002d4:	47c1                	li	a5,16
    800002d6:	10f49363          	bne	s1,a5,800003dc <consoleintr+0x130>
  case C('P'):  // Print process list.
    procdump();
    800002da:	1de020ef          	jal	800024b8 <procdump>
      }
    }
    break;
  }
  
  release(&cons.lock);
    800002de:	0000f517          	auipc	a0,0xf
    800002e2:	56250513          	addi	a0,a0,1378 # 8000f840 <cons>
    800002e6:	1d7000ef          	jal	80000cbc <release>
}
    800002ea:	60e2                	ld	ra,24(sp)
    800002ec:	6442                	ld	s0,16(sp)
    800002ee:	64a2                	ld	s1,8(sp)
    800002f0:	6105                	addi	sp,sp,32
    800002f2:	8082                	ret
  switch(c){
    800002f4:	07f00793          	li	a5,127
    800002f8:	0af48e63          	beq	s1,a5,800003b4 <consoleintr+0x108>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800002fc:	0000f717          	auipc	a4,0xf
    80000300:	54470713          	addi	a4,a4,1348 # 8000f840 <cons>
    80000304:	0a072783          	lw	a5,160(a4)
    80000308:	09872703          	lw	a4,152(a4)
    8000030c:	9f99                	subw	a5,a5,a4
    8000030e:	07f00713          	li	a4,127
    80000312:	fcf766e3          	bltu	a4,a5,800002de <consoleintr+0x32>
      c = (c == '\r') ? '\n' : c;
    80000316:	47b5                	li	a5,13
    80000318:	0cf48563          	beq	s1,a5,800003e2 <consoleintr+0x136>
      consputc(c);
    8000031c:	8526                	mv	a0,s1
    8000031e:	f5dff0ef          	jal	8000027a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    80000322:	0000f717          	auipc	a4,0xf
    80000326:	51e70713          	addi	a4,a4,1310 # 8000f840 <cons>
    8000032a:	0a072683          	lw	a3,160(a4)
    8000032e:	0016879b          	addiw	a5,a3,1
    80000332:	863e                	mv	a2,a5
    80000334:	0af72023          	sw	a5,160(a4)
    80000338:	07f6f693          	andi	a3,a3,127
    8000033c:	9736                	add	a4,a4,a3
    8000033e:	00970c23          	sb	s1,24(a4)
      if(c == '\n' || c == C('D') || cons.e-cons.r == INPUT_BUF_SIZE){
    80000342:	ff648713          	addi	a4,s1,-10
    80000346:	c371                	beqz	a4,8000040a <consoleintr+0x15e>
    80000348:	14f1                	addi	s1,s1,-4
    8000034a:	c0e1                	beqz	s1,8000040a <consoleintr+0x15e>
    8000034c:	0000f717          	auipc	a4,0xf
    80000350:	58c72703          	lw	a4,1420(a4) # 8000f8d8 <cons+0x98>
    80000354:	9f99                	subw	a5,a5,a4
    80000356:	08000713          	li	a4,128
    8000035a:	f8e792e3          	bne	a5,a4,800002de <consoleintr+0x32>
    8000035e:	a075                	j	8000040a <consoleintr+0x15e>
    80000360:	e04a                	sd	s2,0(sp)
    while(cons.e != cons.w &&
    80000362:	0000f717          	auipc	a4,0xf
    80000366:	4de70713          	addi	a4,a4,1246 # 8000f840 <cons>
    8000036a:	0a072783          	lw	a5,160(a4)
    8000036e:	09c72703          	lw	a4,156(a4)
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000372:	0000f497          	auipc	s1,0xf
    80000376:	4ce48493          	addi	s1,s1,1230 # 8000f840 <cons>
    while(cons.e != cons.w &&
    8000037a:	4929                	li	s2,10
    8000037c:	02f70863          	beq	a4,a5,800003ac <consoleintr+0x100>
          cons.buf[(cons.e-1) % INPUT_BUF_SIZE] != '\n'){
    80000380:	37fd                	addiw	a5,a5,-1
    80000382:	07f7f713          	andi	a4,a5,127
    80000386:	9726                	add	a4,a4,s1
    while(cons.e != cons.w &&
    80000388:	01874703          	lbu	a4,24(a4)
    8000038c:	03270263          	beq	a4,s2,800003b0 <consoleintr+0x104>
      cons.e--;
    80000390:	0af4a023          	sw	a5,160(s1)
      consputc(BACKSPACE);
    80000394:	10000513          	li	a0,256
    80000398:	ee3ff0ef          	jal	8000027a <consputc>
    while(cons.e != cons.w &&
    8000039c:	0a04a783          	lw	a5,160(s1)
    800003a0:	09c4a703          	lw	a4,156(s1)
    800003a4:	fcf71ee3          	bne	a4,a5,80000380 <consoleintr+0xd4>
    800003a8:	6902                	ld	s2,0(sp)
    800003aa:	bf15                	j	800002de <consoleintr+0x32>
    800003ac:	6902                	ld	s2,0(sp)
    800003ae:	bf05                	j	800002de <consoleintr+0x32>
    800003b0:	6902                	ld	s2,0(sp)
    800003b2:	b735                	j	800002de <consoleintr+0x32>
    if(cons.e != cons.w){
    800003b4:	0000f717          	auipc	a4,0xf
    800003b8:	48c70713          	addi	a4,a4,1164 # 8000f840 <cons>
    800003bc:	0a072783          	lw	a5,160(a4)
    800003c0:	09c72703          	lw	a4,156(a4)
    800003c4:	f0f70de3          	beq	a4,a5,800002de <consoleintr+0x32>
      cons.e--;
    800003c8:	37fd                	addiw	a5,a5,-1
    800003ca:	0000f717          	auipc	a4,0xf
    800003ce:	50f72b23          	sw	a5,1302(a4) # 8000f8e0 <cons+0xa0>
      consputc(BACKSPACE);
    800003d2:	10000513          	li	a0,256
    800003d6:	ea5ff0ef          	jal	8000027a <consputc>
    800003da:	b711                	j	800002de <consoleintr+0x32>
    if(c != 0 && cons.e-cons.r < INPUT_BUF_SIZE){
    800003dc:	f00481e3          	beqz	s1,800002de <consoleintr+0x32>
    800003e0:	bf31                	j	800002fc <consoleintr+0x50>
      consputc(c);
    800003e2:	4529                	li	a0,10
    800003e4:	e97ff0ef          	jal	8000027a <consputc>
      cons.buf[cons.e++ % INPUT_BUF_SIZE] = c;
    800003e8:	0000f797          	auipc	a5,0xf
    800003ec:	45878793          	addi	a5,a5,1112 # 8000f840 <cons>
    800003f0:	0a07a703          	lw	a4,160(a5)
    800003f4:	0017069b          	addiw	a3,a4,1
    800003f8:	8636                	mv	a2,a3
    800003fa:	0ad7a023          	sw	a3,160(a5)
    800003fe:	07f77713          	andi	a4,a4,127
    80000402:	97ba                	add	a5,a5,a4
    80000404:	4729                	li	a4,10
    80000406:	00e78c23          	sb	a4,24(a5)
        cons.w = cons.e;
    8000040a:	0000f797          	auipc	a5,0xf
    8000040e:	4cc7a923          	sw	a2,1234(a5) # 8000f8dc <cons+0x9c>
        wakeup(&cons.r);
    80000412:	0000f517          	auipc	a0,0xf
    80000416:	4c650513          	addi	a0,a0,1222 # 8000f8d8 <cons+0x98>
    8000041a:	4fd010ef          	jal	80002116 <wakeup>
    8000041e:	b5c1                	j	800002de <consoleintr+0x32>

0000000080000420 <consoleinit>:

void
consoleinit(void)
{
    80000420:	1141                	addi	sp,sp,-16
    80000422:	e406                	sd	ra,8(sp)
    80000424:	e022                	sd	s0,0(sp)
    80000426:	0800                	addi	s0,sp,16
  initlock(&cons.lock, "cons");
    80000428:	00007597          	auipc	a1,0x7
    8000042c:	bd858593          	addi	a1,a1,-1064 # 80007000 <etext>
    80000430:	0000f517          	auipc	a0,0xf
    80000434:	41050513          	addi	a0,a0,1040 # 8000f840 <cons>
    80000438:	766000ef          	jal	80000b9e <initlock>

  uartinit();
    8000043c:	448000ef          	jal	80000884 <uartinit>

  // connect read and write system calls
  // to consoleread and consolewrite.
  devsw[CONSOLE].read = consoleread;
    80000440:	0002a797          	auipc	a5,0x2a
    80000444:	b7078793          	addi	a5,a5,-1168 # 80029fb0 <devsw>
    80000448:	00000717          	auipc	a4,0x0
    8000044c:	d2e70713          	addi	a4,a4,-722 # 80000176 <consoleread>
    80000450:	eb98                	sd	a4,16(a5)
  devsw[CONSOLE].write = consolewrite;
    80000452:	00000717          	auipc	a4,0x0
    80000456:	c8270713          	addi	a4,a4,-894 # 800000d4 <consolewrite>
    8000045a:	ef98                	sd	a4,24(a5)
}
    8000045c:	60a2                	ld	ra,8(sp)
    8000045e:	6402                	ld	s0,0(sp)
    80000460:	0141                	addi	sp,sp,16
    80000462:	8082                	ret

0000000080000464 <printint>:

static char digits[] = "0123456789abcdef";

static void
printint(long long xx, int base, int sign)
{
    80000464:	7139                	addi	sp,sp,-64
    80000466:	fc06                	sd	ra,56(sp)
    80000468:	f822                	sd	s0,48(sp)
    8000046a:	f04a                	sd	s2,32(sp)
    8000046c:	0080                	addi	s0,sp,64
  char buf[20];
  int i;
  unsigned long long x;

  if(sign && (sign = (xx < 0)))
    8000046e:	c219                	beqz	a2,80000474 <printint+0x10>
    80000470:	08054163          	bltz	a0,800004f2 <printint+0x8e>
    x = -xx;
  else
    x = xx;
    80000474:	4301                	li	t1,0

  i = 0;
    80000476:	fc840913          	addi	s2,s0,-56
    x = xx;
    8000047a:	86ca                	mv	a3,s2
  i = 0;
    8000047c:	4701                	li	a4,0
  do {
    buf[i++] = digits[x % base];
    8000047e:	00007817          	auipc	a6,0x7
    80000482:	27280813          	addi	a6,a6,626 # 800076f0 <digits>
    80000486:	88ba                	mv	a7,a4
    80000488:	0017061b          	addiw	a2,a4,1
    8000048c:	8732                	mv	a4,a2
    8000048e:	02b577b3          	remu	a5,a0,a1
    80000492:	97c2                	add	a5,a5,a6
    80000494:	0007c783          	lbu	a5,0(a5)
    80000498:	00f68023          	sb	a5,0(a3)
  } while((x /= base) != 0);
    8000049c:	87aa                	mv	a5,a0
    8000049e:	02b55533          	divu	a0,a0,a1
    800004a2:	0685                	addi	a3,a3,1
    800004a4:	feb7f1e3          	bgeu	a5,a1,80000486 <printint+0x22>

  if(sign)
    800004a8:	00030c63          	beqz	t1,800004c0 <printint+0x5c>
    buf[i++] = '-';
    800004ac:	fe060793          	addi	a5,a2,-32
    800004b0:	00878633          	add	a2,a5,s0
    800004b4:	02d00793          	li	a5,45
    800004b8:	fef60423          	sb	a5,-24(a2)
    800004bc:	0028871b          	addiw	a4,a7,2

  while(--i >= 0)
    800004c0:	02e05463          	blez	a4,800004e8 <printint+0x84>
    800004c4:	f426                	sd	s1,40(sp)
    800004c6:	377d                	addiw	a4,a4,-1
    800004c8:	00e904b3          	add	s1,s2,a4
    800004cc:	197d                	addi	s2,s2,-1
    800004ce:	993a                	add	s2,s2,a4
    800004d0:	1702                	slli	a4,a4,0x20
    800004d2:	9301                	srli	a4,a4,0x20
    800004d4:	40e90933          	sub	s2,s2,a4
    consputc(buf[i]);
    800004d8:	0004c503          	lbu	a0,0(s1)
    800004dc:	d9fff0ef          	jal	8000027a <consputc>
  while(--i >= 0)
    800004e0:	14fd                	addi	s1,s1,-1
    800004e2:	ff249be3          	bne	s1,s2,800004d8 <printint+0x74>
    800004e6:	74a2                	ld	s1,40(sp)
}
    800004e8:	70e2                	ld	ra,56(sp)
    800004ea:	7442                	ld	s0,48(sp)
    800004ec:	7902                	ld	s2,32(sp)
    800004ee:	6121                	addi	sp,sp,64
    800004f0:	8082                	ret
    x = -xx;
    800004f2:	40a00533          	neg	a0,a0
  if(sign && (sign = (xx < 0)))
    800004f6:	4305                	li	t1,1
    x = -xx;
    800004f8:	bfbd                	j	80000476 <printint+0x12>

00000000800004fa <printf>:
}

// Print to the console.
int
printf(char *fmt, ...)
{
    800004fa:	7131                	addi	sp,sp,-192
    800004fc:	fc86                	sd	ra,120(sp)
    800004fe:	f8a2                	sd	s0,112(sp)
    80000500:	f0ca                	sd	s2,96(sp)
    80000502:	0100                	addi	s0,sp,128
    80000504:	892a                	mv	s2,a0
    80000506:	e40c                	sd	a1,8(s0)
    80000508:	e810                	sd	a2,16(s0)
    8000050a:	ec14                	sd	a3,24(s0)
    8000050c:	f018                	sd	a4,32(s0)
    8000050e:	f41c                	sd	a5,40(s0)
    80000510:	03043823          	sd	a6,48(s0)
    80000514:	03143c23          	sd	a7,56(s0)
  va_list ap;
  int i, cx, c0, c1, c2;
  char *s;

  if(panicking == 0)
    80000518:	00007797          	auipc	a5,0x7
    8000051c:	2fc7a783          	lw	a5,764(a5) # 80007814 <panicking>
    80000520:	cf9d                	beqz	a5,8000055e <printf+0x64>
    acquire(&pr.lock);

  va_start(ap, fmt);
    80000522:	00840793          	addi	a5,s0,8
    80000526:	f8f43423          	sd	a5,-120(s0)
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    8000052a:	00094503          	lbu	a0,0(s2)
    8000052e:	22050663          	beqz	a0,8000075a <printf+0x260>
    80000532:	f4a6                	sd	s1,104(sp)
    80000534:	ecce                	sd	s3,88(sp)
    80000536:	e8d2                	sd	s4,80(sp)
    80000538:	e4d6                	sd	s5,72(sp)
    8000053a:	e0da                	sd	s6,64(sp)
    8000053c:	fc5e                	sd	s7,56(sp)
    8000053e:	f862                	sd	s8,48(sp)
    80000540:	f06a                	sd	s10,32(sp)
    80000542:	ec6e                	sd	s11,24(sp)
    80000544:	4a01                	li	s4,0
    if(cx != '%'){
    80000546:	02500993          	li	s3,37
      printint(va_arg(ap, uint64), 10, 1);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
      printint(va_arg(ap, uint64), 10, 1);
      i += 2;
    } else if(c0 == 'u'){
    8000054a:	07500c13          	li	s8,117
      printint(va_arg(ap, uint64), 10, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
      printint(va_arg(ap, uint64), 10, 0);
      i += 2;
    } else if(c0 == 'x'){
    8000054e:	07800d13          	li	s10,120
      printint(va_arg(ap, uint64), 16, 0);
      i += 1;
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
      printint(va_arg(ap, uint64), 16, 0);
      i += 2;
    } else if(c0 == 'p'){
    80000552:	07000d93          	li	s11,112
      printint(va_arg(ap, uint64), 10, 0);
    80000556:	4b29                	li	s6,10
    if(c0 == 'd'){
    80000558:	06400b93          	li	s7,100
    8000055c:	a015                	j	80000580 <printf+0x86>
    acquire(&pr.lock);
    8000055e:	0000f517          	auipc	a0,0xf
    80000562:	38a50513          	addi	a0,a0,906 # 8000f8e8 <pr>
    80000566:	6c2000ef          	jal	80000c28 <acquire>
    8000056a:	bf65                	j	80000522 <printf+0x28>
      consputc(cx);
    8000056c:	d0fff0ef          	jal	8000027a <consputc>
      continue;
    80000570:	84d2                	mv	s1,s4
  for(i = 0; (cx = fmt[i] & 0xff) != 0; i++){
    80000572:	2485                	addiw	s1,s1,1
    80000574:	8a26                	mv	s4,s1
    80000576:	94ca                	add	s1,s1,s2
    80000578:	0004c503          	lbu	a0,0(s1)
    8000057c:	1c050663          	beqz	a0,80000748 <printf+0x24e>
    if(cx != '%'){
    80000580:	ff3516e3          	bne	a0,s3,8000056c <printf+0x72>
    i++;
    80000584:	001a079b          	addiw	a5,s4,1
    80000588:	84be                	mv	s1,a5
    c0 = fmt[i+0] & 0xff;
    8000058a:	00f90733          	add	a4,s2,a5
    8000058e:	00074a83          	lbu	s5,0(a4)
    if(c0) c1 = fmt[i+1] & 0xff;
    80000592:	200a8963          	beqz	s5,800007a4 <printf+0x2aa>
    80000596:	00174683          	lbu	a3,1(a4)
    if(c1) c2 = fmt[i+2] & 0xff;
    8000059a:	1e068c63          	beqz	a3,80000792 <printf+0x298>
    if(c0 == 'd'){
    8000059e:	037a8863          	beq	s5,s7,800005ce <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    800005a2:	f94a8713          	addi	a4,s5,-108
    800005a6:	00173713          	seqz	a4,a4
    800005aa:	f9c68613          	addi	a2,a3,-100
    800005ae:	ee05                	bnez	a2,800005e6 <printf+0xec>
    800005b0:	cb1d                	beqz	a4,800005e6 <printf+0xec>
      printint(va_arg(ap, uint64), 10, 1);
    800005b2:	f8843783          	ld	a5,-120(s0)
    800005b6:	00878713          	addi	a4,a5,8
    800005ba:	f8e43423          	sd	a4,-120(s0)
    800005be:	4605                	li	a2,1
    800005c0:	85da                	mv	a1,s6
    800005c2:	6388                	ld	a0,0(a5)
    800005c4:	ea1ff0ef          	jal	80000464 <printint>
      i += 1;
    800005c8:	002a049b          	addiw	s1,s4,2
    800005cc:	b75d                	j	80000572 <printf+0x78>
      printint(va_arg(ap, int), 10, 1);
    800005ce:	f8843783          	ld	a5,-120(s0)
    800005d2:	00878713          	addi	a4,a5,8
    800005d6:	f8e43423          	sd	a4,-120(s0)
    800005da:	4605                	li	a2,1
    800005dc:	85da                	mv	a1,s6
    800005de:	4388                	lw	a0,0(a5)
    800005e0:	e85ff0ef          	jal	80000464 <printint>
    800005e4:	b779                	j	80000572 <printf+0x78>
    if(c1) c2 = fmt[i+2] & 0xff;
    800005e6:	97ca                	add	a5,a5,s2
    800005e8:	8636                	mv	a2,a3
    800005ea:	0027c683          	lbu	a3,2(a5)
    800005ee:	a2c9                	j	800007b0 <printf+0x2b6>
      printint(va_arg(ap, uint64), 10, 1);
    800005f0:	f8843783          	ld	a5,-120(s0)
    800005f4:	00878713          	addi	a4,a5,8
    800005f8:	f8e43423          	sd	a4,-120(s0)
    800005fc:	4605                	li	a2,1
    800005fe:	45a9                	li	a1,10
    80000600:	6388                	ld	a0,0(a5)
    80000602:	e63ff0ef          	jal	80000464 <printint>
      i += 2;
    80000606:	003a049b          	addiw	s1,s4,3
    8000060a:	b7a5                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint32), 10, 0);
    8000060c:	f8843783          	ld	a5,-120(s0)
    80000610:	00878713          	addi	a4,a5,8
    80000614:	f8e43423          	sd	a4,-120(s0)
    80000618:	4601                	li	a2,0
    8000061a:	85da                	mv	a1,s6
    8000061c:	0007e503          	lwu	a0,0(a5)
    80000620:	e45ff0ef          	jal	80000464 <printint>
    80000624:	b7b9                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000626:	f8843783          	ld	a5,-120(s0)
    8000062a:	00878713          	addi	a4,a5,8
    8000062e:	f8e43423          	sd	a4,-120(s0)
    80000632:	4601                	li	a2,0
    80000634:	85da                	mv	a1,s6
    80000636:	6388                	ld	a0,0(a5)
    80000638:	e2dff0ef          	jal	80000464 <printint>
      i += 1;
    8000063c:	002a049b          	addiw	s1,s4,2
    80000640:	bf0d                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 10, 0);
    80000642:	f8843783          	ld	a5,-120(s0)
    80000646:	00878713          	addi	a4,a5,8
    8000064a:	f8e43423          	sd	a4,-120(s0)
    8000064e:	4601                	li	a2,0
    80000650:	45a9                	li	a1,10
    80000652:	6388                	ld	a0,0(a5)
    80000654:	e11ff0ef          	jal	80000464 <printint>
      i += 2;
    80000658:	003a049b          	addiw	s1,s4,3
    8000065c:	bf19                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint32), 16, 0);
    8000065e:	f8843783          	ld	a5,-120(s0)
    80000662:	00878713          	addi	a4,a5,8
    80000666:	f8e43423          	sd	a4,-120(s0)
    8000066a:	4601                	li	a2,0
    8000066c:	45c1                	li	a1,16
    8000066e:	0007e503          	lwu	a0,0(a5)
    80000672:	df3ff0ef          	jal	80000464 <printint>
    80000676:	bdf5                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000678:	f8843783          	ld	a5,-120(s0)
    8000067c:	00878713          	addi	a4,a5,8
    80000680:	f8e43423          	sd	a4,-120(s0)
    80000684:	45c1                	li	a1,16
    80000686:	6388                	ld	a0,0(a5)
    80000688:	dddff0ef          	jal	80000464 <printint>
      i += 1;
    8000068c:	002a049b          	addiw	s1,s4,2
    80000690:	b5cd                	j	80000572 <printf+0x78>
      printint(va_arg(ap, uint64), 16, 0);
    80000692:	f8843783          	ld	a5,-120(s0)
    80000696:	00878713          	addi	a4,a5,8
    8000069a:	f8e43423          	sd	a4,-120(s0)
    8000069e:	4601                	li	a2,0
    800006a0:	45c1                	li	a1,16
    800006a2:	6388                	ld	a0,0(a5)
    800006a4:	dc1ff0ef          	jal	80000464 <printint>
      i += 2;
    800006a8:	003a049b          	addiw	s1,s4,3
    800006ac:	b5d9                	j	80000572 <printf+0x78>
    800006ae:	f466                	sd	s9,40(sp)
      printptr(va_arg(ap, uint64));
    800006b0:	f8843783          	ld	a5,-120(s0)
    800006b4:	00878713          	addi	a4,a5,8
    800006b8:	f8e43423          	sd	a4,-120(s0)
    800006bc:	0007ba83          	ld	s5,0(a5)
  consputc('0');
    800006c0:	03000513          	li	a0,48
    800006c4:	bb7ff0ef          	jal	8000027a <consputc>
  consputc('x');
    800006c8:	07800513          	li	a0,120
    800006cc:	bafff0ef          	jal	8000027a <consputc>
    800006d0:	4a41                	li	s4,16
    consputc(digits[x >> (sizeof(uint64) * 8 - 4)]);
    800006d2:	00007c97          	auipc	s9,0x7
    800006d6:	01ec8c93          	addi	s9,s9,30 # 800076f0 <digits>
    800006da:	03cad793          	srli	a5,s5,0x3c
    800006de:	97e6                	add	a5,a5,s9
    800006e0:	0007c503          	lbu	a0,0(a5)
    800006e4:	b97ff0ef          	jal	8000027a <consputc>
  for (i = 0; i < (sizeof(uint64) * 2); i++, x <<= 4)
    800006e8:	0a92                	slli	s5,s5,0x4
    800006ea:	3a7d                	addiw	s4,s4,-1
    800006ec:	fe0a17e3          	bnez	s4,800006da <printf+0x1e0>
    800006f0:	7ca2                	ld	s9,40(sp)
    800006f2:	b541                	j	80000572 <printf+0x78>
    } else if(c0 == 'c'){
      consputc(va_arg(ap, uint));
    800006f4:	f8843783          	ld	a5,-120(s0)
    800006f8:	00878713          	addi	a4,a5,8
    800006fc:	f8e43423          	sd	a4,-120(s0)
    80000700:	4388                	lw	a0,0(a5)
    80000702:	b79ff0ef          	jal	8000027a <consputc>
    80000706:	b5b5                	j	80000572 <printf+0x78>
    } else if(c0 == 's'){
      if((s = va_arg(ap, char*)) == 0)
    80000708:	f8843783          	ld	a5,-120(s0)
    8000070c:	00878713          	addi	a4,a5,8
    80000710:	f8e43423          	sd	a4,-120(s0)
    80000714:	0007ba03          	ld	s4,0(a5)
    80000718:	000a0d63          	beqz	s4,80000732 <printf+0x238>
        s = "(null)";
      for(; *s; s++)
    8000071c:	000a4503          	lbu	a0,0(s4)
    80000720:	e40509e3          	beqz	a0,80000572 <printf+0x78>
        consputc(*s);
    80000724:	b57ff0ef          	jal	8000027a <consputc>
      for(; *s; s++)
    80000728:	0a05                	addi	s4,s4,1
    8000072a:	000a4503          	lbu	a0,0(s4)
    8000072e:	f97d                	bnez	a0,80000724 <printf+0x22a>
    80000730:	b589                	j	80000572 <printf+0x78>
        s = "(null)";
    80000732:	00007a17          	auipc	s4,0x7
    80000736:	8d6a0a13          	addi	s4,s4,-1834 # 80007008 <etext+0x8>
      for(; *s; s++)
    8000073a:	02800513          	li	a0,40
    8000073e:	b7dd                	j	80000724 <printf+0x22a>
    } else if(c0 == '%'){
      consputc('%');
    80000740:	8556                	mv	a0,s5
    80000742:	b39ff0ef          	jal	8000027a <consputc>
    80000746:	b535                	j	80000572 <printf+0x78>
    80000748:	74a6                	ld	s1,104(sp)
    8000074a:	69e6                	ld	s3,88(sp)
    8000074c:	6a46                	ld	s4,80(sp)
    8000074e:	6aa6                	ld	s5,72(sp)
    80000750:	6b06                	ld	s6,64(sp)
    80000752:	7be2                	ld	s7,56(sp)
    80000754:	7c42                	ld	s8,48(sp)
    80000756:	7d02                	ld	s10,32(sp)
    80000758:	6de2                	ld	s11,24(sp)
    }

  }
  va_end(ap);

  if(panicking == 0)
    8000075a:	00007797          	auipc	a5,0x7
    8000075e:	0ba7a783          	lw	a5,186(a5) # 80007814 <panicking>
    80000762:	c38d                	beqz	a5,80000784 <printf+0x28a>
    release(&pr.lock);

  return 0;
}
    80000764:	4501                	li	a0,0
    80000766:	70e6                	ld	ra,120(sp)
    80000768:	7446                	ld	s0,112(sp)
    8000076a:	7906                	ld	s2,96(sp)
    8000076c:	6129                	addi	sp,sp,192
    8000076e:	8082                	ret
    80000770:	74a6                	ld	s1,104(sp)
    80000772:	69e6                	ld	s3,88(sp)
    80000774:	6a46                	ld	s4,80(sp)
    80000776:	6aa6                	ld	s5,72(sp)
    80000778:	6b06                	ld	s6,64(sp)
    8000077a:	7be2                	ld	s7,56(sp)
    8000077c:	7c42                	ld	s8,48(sp)
    8000077e:	7d02                	ld	s10,32(sp)
    80000780:	6de2                	ld	s11,24(sp)
    80000782:	bfe1                	j	8000075a <printf+0x260>
    release(&pr.lock);
    80000784:	0000f517          	auipc	a0,0xf
    80000788:	16450513          	addi	a0,a0,356 # 8000f8e8 <pr>
    8000078c:	530000ef          	jal	80000cbc <release>
  return 0;
    80000790:	bfd1                	j	80000764 <printf+0x26a>
    if(c0 == 'd'){
    80000792:	e37a8ee3          	beq	s5,s7,800005ce <printf+0xd4>
    } else if(c0 == 'l' && c1 == 'd'){
    80000796:	f94a8713          	addi	a4,s5,-108
    8000079a:	00173713          	seqz	a4,a4
    8000079e:	8636                	mv	a2,a3
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007a0:	4781                	li	a5,0
    800007a2:	a00d                	j	800007c4 <printf+0x2ca>
    } else if(c0 == 'l' && c1 == 'd'){
    800007a4:	f94a8713          	addi	a4,s5,-108
    800007a8:	00173713          	seqz	a4,a4
    c1 = c2 = 0;
    800007ac:	8656                	mv	a2,s5
    800007ae:	86d6                	mv	a3,s5
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'd'){
    800007b0:	f9460793          	addi	a5,a2,-108
    800007b4:	0017b793          	seqz	a5,a5
    800007b8:	8ff9                	and	a5,a5,a4
    800007ba:	f9c68593          	addi	a1,a3,-100
    800007be:	e199                	bnez	a1,800007c4 <printf+0x2ca>
    800007c0:	e20798e3          	bnez	a5,800005f0 <printf+0xf6>
    } else if(c0 == 'u'){
    800007c4:	e58a84e3          	beq	s5,s8,8000060c <printf+0x112>
    } else if(c0 == 'l' && c1 == 'u'){
    800007c8:	f8b60593          	addi	a1,a2,-117
    800007cc:	e199                	bnez	a1,800007d2 <printf+0x2d8>
    800007ce:	e4071ce3          	bnez	a4,80000626 <printf+0x12c>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'u'){
    800007d2:	f8b68593          	addi	a1,a3,-117
    800007d6:	e199                	bnez	a1,800007dc <printf+0x2e2>
    800007d8:	e60795e3          	bnez	a5,80000642 <printf+0x148>
    } else if(c0 == 'x'){
    800007dc:	e9aa81e3          	beq	s5,s10,8000065e <printf+0x164>
    } else if(c0 == 'l' && c1 == 'x'){
    800007e0:	f8860613          	addi	a2,a2,-120
    800007e4:	e219                	bnez	a2,800007ea <printf+0x2f0>
    800007e6:	e80719e3          	bnez	a4,80000678 <printf+0x17e>
    } else if(c0 == 'l' && c1 == 'l' && c2 == 'x'){
    800007ea:	f8868693          	addi	a3,a3,-120
    800007ee:	e299                	bnez	a3,800007f4 <printf+0x2fa>
    800007f0:	ea0791e3          	bnez	a5,80000692 <printf+0x198>
    } else if(c0 == 'p'){
    800007f4:	ebba8de3          	beq	s5,s11,800006ae <printf+0x1b4>
    } else if(c0 == 'c'){
    800007f8:	06300793          	li	a5,99
    800007fc:	eefa8ce3          	beq	s5,a5,800006f4 <printf+0x1fa>
    } else if(c0 == 's'){
    80000800:	07300793          	li	a5,115
    80000804:	f0fa82e3          	beq	s5,a5,80000708 <printf+0x20e>
    } else if(c0 == '%'){
    80000808:	02500793          	li	a5,37
    8000080c:	f2fa8ae3          	beq	s5,a5,80000740 <printf+0x246>
    } else if(c0 == 0){
    80000810:	f60a80e3          	beqz	s5,80000770 <printf+0x276>
      consputc('%');
    80000814:	02500513          	li	a0,37
    80000818:	a63ff0ef          	jal	8000027a <consputc>
      consputc(c0);
    8000081c:	8556                	mv	a0,s5
    8000081e:	a5dff0ef          	jal	8000027a <consputc>
    80000822:	bb81                	j	80000572 <printf+0x78>

0000000080000824 <panic>:

void
panic(char *s)
{
    80000824:	1101                	addi	sp,sp,-32
    80000826:	ec06                	sd	ra,24(sp)
    80000828:	e822                	sd	s0,16(sp)
    8000082a:	e426                	sd	s1,8(sp)
    8000082c:	e04a                	sd	s2,0(sp)
    8000082e:	1000                	addi	s0,sp,32
    80000830:	892a                	mv	s2,a0
  panicking = 1;
    80000832:	4485                	li	s1,1
    80000834:	00007797          	auipc	a5,0x7
    80000838:	fe97a023          	sw	s1,-32(a5) # 80007814 <panicking>
  printf("panic: ");
    8000083c:	00006517          	auipc	a0,0x6
    80000840:	7dc50513          	addi	a0,a0,2012 # 80007018 <etext+0x18>
    80000844:	cb7ff0ef          	jal	800004fa <printf>
  printf("%s\n", s);
    80000848:	85ca                	mv	a1,s2
    8000084a:	00006517          	auipc	a0,0x6
    8000084e:	7d650513          	addi	a0,a0,2006 # 80007020 <etext+0x20>
    80000852:	ca9ff0ef          	jal	800004fa <printf>
  panicked = 1; // freeze uart output from other CPUs
    80000856:	00007797          	auipc	a5,0x7
    8000085a:	fa97ad23          	sw	s1,-70(a5) # 80007810 <panicked>
  for(;;)
    8000085e:	a001                	j	8000085e <panic+0x3a>

0000000080000860 <printfinit>:
    ;
}

void
printfinit(void)
{
    80000860:	1141                	addi	sp,sp,-16
    80000862:	e406                	sd	ra,8(sp)
    80000864:	e022                	sd	s0,0(sp)
    80000866:	0800                	addi	s0,sp,16
  initlock(&pr.lock, "pr");
    80000868:	00006597          	auipc	a1,0x6
    8000086c:	7c058593          	addi	a1,a1,1984 # 80007028 <etext+0x28>
    80000870:	0000f517          	auipc	a0,0xf
    80000874:	07850513          	addi	a0,a0,120 # 8000f8e8 <pr>
    80000878:	326000ef          	jal	80000b9e <initlock>
}
    8000087c:	60a2                	ld	ra,8(sp)
    8000087e:	6402                	ld	s0,0(sp)
    80000880:	0141                	addi	sp,sp,16
    80000882:	8082                	ret

0000000080000884 <uartinit>:
extern volatile int panicking; // from printf.c
extern volatile int panicked; // from printf.c

void
uartinit(void)
{
    80000884:	1141                	addi	sp,sp,-16
    80000886:	e406                	sd	ra,8(sp)
    80000888:	e022                	sd	s0,0(sp)
    8000088a:	0800                	addi	s0,sp,16
  // disable interrupts.
  WriteReg(IER, 0x00);
    8000088c:	100007b7          	lui	a5,0x10000
    80000890:	000780a3          	sb	zero,1(a5) # 10000001 <_entry-0x6fffffff>

  // special mode to set baud rate.
  WriteReg(LCR, LCR_BAUD_LATCH);
    80000894:	10000737          	lui	a4,0x10000
    80000898:	f8000693          	li	a3,-128
    8000089c:	00d701a3          	sb	a3,3(a4) # 10000003 <_entry-0x6ffffffd>

  // LSB for baud rate of 38.4K.
  WriteReg(0, 0x03);
    800008a0:	468d                	li	a3,3
    800008a2:	10000637          	lui	a2,0x10000
    800008a6:	00d60023          	sb	a3,0(a2) # 10000000 <_entry-0x70000000>

  // MSB for baud rate of 38.4K.
  WriteReg(1, 0x00);
    800008aa:	000780a3          	sb	zero,1(a5)

  // leave set-baud mode,
  // and set word length to 8 bits, no parity.
  WriteReg(LCR, LCR_EIGHT_BITS);
    800008ae:	00d701a3          	sb	a3,3(a4)

  // reset and enable FIFOs.
  WriteReg(FCR, FCR_FIFO_ENABLE | FCR_FIFO_CLEAR);
    800008b2:	8732                	mv	a4,a2
    800008b4:	461d                	li	a2,7
    800008b6:	00c70123          	sb	a2,2(a4)

  // enable transmit and receive interrupts.
  WriteReg(IER, IER_TX_ENABLE | IER_RX_ENABLE);
    800008ba:	00d780a3          	sb	a3,1(a5)

  initlock(&tx_lock, "uart");
    800008be:	00006597          	auipc	a1,0x6
    800008c2:	77258593          	addi	a1,a1,1906 # 80007030 <etext+0x30>
    800008c6:	0000f517          	auipc	a0,0xf
    800008ca:	03a50513          	addi	a0,a0,58 # 8000f900 <tx_lock>
    800008ce:	2d0000ef          	jal	80000b9e <initlock>
}
    800008d2:	60a2                	ld	ra,8(sp)
    800008d4:	6402                	ld	s0,0(sp)
    800008d6:	0141                	addi	sp,sp,16
    800008d8:	8082                	ret

00000000800008da <uartwrite>:
// transmit buf[] to the uart. it blocks if the
// uart is busy, so it cannot be called from
// interrupts, only from write() system calls.
void
uartwrite(char buf[], int n)
{
    800008da:	715d                	addi	sp,sp,-80
    800008dc:	e486                	sd	ra,72(sp)
    800008de:	e0a2                	sd	s0,64(sp)
    800008e0:	fc26                	sd	s1,56(sp)
    800008e2:	ec56                	sd	s5,24(sp)
    800008e4:	0880                	addi	s0,sp,80
    800008e6:	8aaa                	mv	s5,a0
    800008e8:	84ae                	mv	s1,a1
  acquire(&tx_lock);
    800008ea:	0000f517          	auipc	a0,0xf
    800008ee:	01650513          	addi	a0,a0,22 # 8000f900 <tx_lock>
    800008f2:	336000ef          	jal	80000c28 <acquire>

  int i = 0;
  while(i < n){ 
    800008f6:	06905063          	blez	s1,80000956 <uartwrite+0x7c>
    800008fa:	f84a                	sd	s2,48(sp)
    800008fc:	f44e                	sd	s3,40(sp)
    800008fe:	f052                	sd	s4,32(sp)
    80000900:	e85a                	sd	s6,16(sp)
    80000902:	e45e                	sd	s7,8(sp)
    80000904:	8a56                	mv	s4,s5
    80000906:	9aa6                	add	s5,s5,s1
    while(tx_busy != 0){
    80000908:	00007497          	auipc	s1,0x7
    8000090c:	f1448493          	addi	s1,s1,-236 # 8000781c <tx_busy>
      // wait for a UART transmit-complete interrupt
      // to set tx_busy to 0.
      sleep(&tx_chan, &tx_lock);
    80000910:	0000f997          	auipc	s3,0xf
    80000914:	ff098993          	addi	s3,s3,-16 # 8000f900 <tx_lock>
    80000918:	00007917          	auipc	s2,0x7
    8000091c:	f0090913          	addi	s2,s2,-256 # 80007818 <tx_chan>
    }   
      
    WriteReg(THR, buf[i]);
    80000920:	10000bb7          	lui	s7,0x10000
    i += 1;
    tx_busy = 1;
    80000924:	4b05                	li	s6,1
    80000926:	a005                	j	80000946 <uartwrite+0x6c>
      sleep(&tx_chan, &tx_lock);
    80000928:	85ce                	mv	a1,s3
    8000092a:	854a                	mv	a0,s2
    8000092c:	79e010ef          	jal	800020ca <sleep>
    while(tx_busy != 0){
    80000930:	409c                	lw	a5,0(s1)
    80000932:	fbfd                	bnez	a5,80000928 <uartwrite+0x4e>
    WriteReg(THR, buf[i]);
    80000934:	000a4783          	lbu	a5,0(s4)
    80000938:	00fb8023          	sb	a5,0(s7) # 10000000 <_entry-0x70000000>
    tx_busy = 1;
    8000093c:	0164a023          	sw	s6,0(s1)
  while(i < n){ 
    80000940:	0a05                	addi	s4,s4,1
    80000942:	015a0563          	beq	s4,s5,8000094c <uartwrite+0x72>
    while(tx_busy != 0){
    80000946:	409c                	lw	a5,0(s1)
    80000948:	f3e5                	bnez	a5,80000928 <uartwrite+0x4e>
    8000094a:	b7ed                	j	80000934 <uartwrite+0x5a>
    8000094c:	7942                	ld	s2,48(sp)
    8000094e:	79a2                	ld	s3,40(sp)
    80000950:	7a02                	ld	s4,32(sp)
    80000952:	6b42                	ld	s6,16(sp)
    80000954:	6ba2                	ld	s7,8(sp)
  }

  release(&tx_lock);
    80000956:	0000f517          	auipc	a0,0xf
    8000095a:	faa50513          	addi	a0,a0,-86 # 8000f900 <tx_lock>
    8000095e:	35e000ef          	jal	80000cbc <release>
}
    80000962:	60a6                	ld	ra,72(sp)
    80000964:	6406                	ld	s0,64(sp)
    80000966:	74e2                	ld	s1,56(sp)
    80000968:	6ae2                	ld	s5,24(sp)
    8000096a:	6161                	addi	sp,sp,80
    8000096c:	8082                	ret

000000008000096e <uartputc_sync>:
// interrupts, for use by kernel printf() and
// to echo characters. it spins waiting for the uart's
// output register to be empty.
void
uartputc_sync(int c)
{
    8000096e:	1101                	addi	sp,sp,-32
    80000970:	ec06                	sd	ra,24(sp)
    80000972:	e822                	sd	s0,16(sp)
    80000974:	e426                	sd	s1,8(sp)
    80000976:	1000                	addi	s0,sp,32
    80000978:	84aa                	mv	s1,a0
  if(panicking == 0)
    8000097a:	00007797          	auipc	a5,0x7
    8000097e:	e9a7a783          	lw	a5,-358(a5) # 80007814 <panicking>
    80000982:	cf95                	beqz	a5,800009be <uartputc_sync+0x50>
    push_off();

  if(panicked){
    80000984:	00007797          	auipc	a5,0x7
    80000988:	e8c7a783          	lw	a5,-372(a5) # 80007810 <panicked>
    8000098c:	ef85                	bnez	a5,800009c4 <uartputc_sync+0x56>
    for(;;)
      ;
  }

  // wait for Transmit Holding Empty to be set in LSR.
  while((ReadReg(LSR) & LSR_TX_IDLE) == 0)
    8000098e:	10000737          	lui	a4,0x10000
    80000992:	0715                	addi	a4,a4,5 # 10000005 <_entry-0x6ffffffb>
    80000994:	00074783          	lbu	a5,0(a4)
    80000998:	0207f793          	andi	a5,a5,32
    8000099c:	dfe5                	beqz	a5,80000994 <uartputc_sync+0x26>
    ;
  WriteReg(THR, c);
    8000099e:	0ff4f513          	zext.b	a0,s1
    800009a2:	100007b7          	lui	a5,0x10000
    800009a6:	00a78023          	sb	a0,0(a5) # 10000000 <_entry-0x70000000>

  if(panicking == 0)
    800009aa:	00007797          	auipc	a5,0x7
    800009ae:	e6a7a783          	lw	a5,-406(a5) # 80007814 <panicking>
    800009b2:	cb91                	beqz	a5,800009c6 <uartputc_sync+0x58>
    pop_off();
}
    800009b4:	60e2                	ld	ra,24(sp)
    800009b6:	6442                	ld	s0,16(sp)
    800009b8:	64a2                	ld	s1,8(sp)
    800009ba:	6105                	addi	sp,sp,32
    800009bc:	8082                	ret
    push_off();
    800009be:	226000ef          	jal	80000be4 <push_off>
    800009c2:	b7c9                	j	80000984 <uartputc_sync+0x16>
    for(;;)
    800009c4:	a001                	j	800009c4 <uartputc_sync+0x56>
    pop_off();
    800009c6:	2a6000ef          	jal	80000c6c <pop_off>
}
    800009ca:	b7ed                	j	800009b4 <uartputc_sync+0x46>

00000000800009cc <uartgetc>:

// read one input character from the UART.
// return -1 if none is waiting.
int
uartgetc(void)
{
    800009cc:	1141                	addi	sp,sp,-16
    800009ce:	e406                	sd	ra,8(sp)
    800009d0:	e022                	sd	s0,0(sp)
    800009d2:	0800                	addi	s0,sp,16
  if(ReadReg(LSR) & LSR_RX_READY){
    800009d4:	100007b7          	lui	a5,0x10000
    800009d8:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    800009dc:	8b85                	andi	a5,a5,1
    800009de:	cb89                	beqz	a5,800009f0 <uartgetc+0x24>
    // input data is ready.
    return ReadReg(RHR);
    800009e0:	100007b7          	lui	a5,0x10000
    800009e4:	0007c503          	lbu	a0,0(a5) # 10000000 <_entry-0x70000000>
  } else {
    return -1;
  }
}
    800009e8:	60a2                	ld	ra,8(sp)
    800009ea:	6402                	ld	s0,0(sp)
    800009ec:	0141                	addi	sp,sp,16
    800009ee:	8082                	ret
    return -1;
    800009f0:	557d                	li	a0,-1
    800009f2:	bfdd                	j	800009e8 <uartgetc+0x1c>

00000000800009f4 <uartintr>:
// handle a uart interrupt, raised because input has
// arrived, or the uart is ready for more output, or
// both. called from devintr().
void
uartintr(void)
{
    800009f4:	1101                	addi	sp,sp,-32
    800009f6:	ec06                	sd	ra,24(sp)
    800009f8:	e822                	sd	s0,16(sp)
    800009fa:	e426                	sd	s1,8(sp)
    800009fc:	1000                	addi	s0,sp,32
  ReadReg(ISR); // acknowledge the interrupt
    800009fe:	100007b7          	lui	a5,0x10000
    80000a02:	0027c783          	lbu	a5,2(a5) # 10000002 <_entry-0x6ffffffe>

  acquire(&tx_lock);
    80000a06:	0000f517          	auipc	a0,0xf
    80000a0a:	efa50513          	addi	a0,a0,-262 # 8000f900 <tx_lock>
    80000a0e:	21a000ef          	jal	80000c28 <acquire>
  if(ReadReg(LSR) & LSR_TX_IDLE){
    80000a12:	100007b7          	lui	a5,0x10000
    80000a16:	0057c783          	lbu	a5,5(a5) # 10000005 <_entry-0x6ffffffb>
    80000a1a:	0207f793          	andi	a5,a5,32
    80000a1e:	ef99                	bnez	a5,80000a3c <uartintr+0x48>
    // UART finished transmitting; wake up sending thread.
    tx_busy = 0;
    wakeup(&tx_chan);
  }
  release(&tx_lock);
    80000a20:	0000f517          	auipc	a0,0xf
    80000a24:	ee050513          	addi	a0,a0,-288 # 8000f900 <tx_lock>
    80000a28:	294000ef          	jal	80000cbc <release>

  // read and process incoming characters.
  while(1){
    int c = uartgetc();
    if(c == -1)
    80000a2c:	54fd                	li	s1,-1
    int c = uartgetc();
    80000a2e:	f9fff0ef          	jal	800009cc <uartgetc>
    if(c == -1)
    80000a32:	02950063          	beq	a0,s1,80000a52 <uartintr+0x5e>
      break;
    consoleintr(c);
    80000a36:	877ff0ef          	jal	800002ac <consoleintr>
  while(1){
    80000a3a:	bfd5                	j	80000a2e <uartintr+0x3a>
    tx_busy = 0;
    80000a3c:	00007797          	auipc	a5,0x7
    80000a40:	de07a023          	sw	zero,-544(a5) # 8000781c <tx_busy>
    wakeup(&tx_chan);
    80000a44:	00007517          	auipc	a0,0x7
    80000a48:	dd450513          	addi	a0,a0,-556 # 80007818 <tx_chan>
    80000a4c:	6ca010ef          	jal	80002116 <wakeup>
    80000a50:	bfc1                	j	80000a20 <uartintr+0x2c>
  }
}
    80000a52:	60e2                	ld	ra,24(sp)
    80000a54:	6442                	ld	s0,16(sp)
    80000a56:	64a2                	ld	s1,8(sp)
    80000a58:	6105                	addi	sp,sp,32
    80000a5a:	8082                	ret

0000000080000a5c <kfree>:
// which normally should have been returned by a
// call to kalloc().  (The exception is when
// initializing the allocator; see kinit above.)
void
kfree(void *pa)
{
    80000a5c:	1101                	addi	sp,sp,-32
    80000a5e:	ec06                	sd	ra,24(sp)
    80000a60:	e822                	sd	s0,16(sp)
    80000a62:	e426                	sd	s1,8(sp)
    80000a64:	e04a                	sd	s2,0(sp)
    80000a66:	1000                	addi	s0,sp,32
  struct run *r;

  if(((uint64)pa % PGSIZE) != 0 || (char*)pa < end || (uint64)pa >= PHYSTOP)
    80000a68:	0002a797          	auipc	a5,0x2a
    80000a6c:	6e078793          	addi	a5,a5,1760 # 8002b148 <end>
    80000a70:	00f53733          	sltu	a4,a0,a5
    80000a74:	47c5                	li	a5,17
    80000a76:	07ee                	slli	a5,a5,0x1b
    80000a78:	17fd                	addi	a5,a5,-1
    80000a7a:	00a7b7b3          	sltu	a5,a5,a0
    80000a7e:	8fd9                	or	a5,a5,a4
    80000a80:	ef95                	bnez	a5,80000abc <kfree+0x60>
    80000a82:	84aa                	mv	s1,a0
    80000a84:	03451793          	slli	a5,a0,0x34
    80000a88:	eb95                	bnez	a5,80000abc <kfree+0x60>
    panic("kfree");

  // Fill with junk to catch dangling refs.
  memset(pa, 1, PGSIZE);
    80000a8a:	6605                	lui	a2,0x1
    80000a8c:	4585                	li	a1,1
    80000a8e:	26a000ef          	jal	80000cf8 <memset>

  r = (struct run*)pa;

  acquire(&kmem.lock);
    80000a92:	0000f917          	auipc	s2,0xf
    80000a96:	e8690913          	addi	s2,s2,-378 # 8000f918 <kmem>
    80000a9a:	854a                	mv	a0,s2
    80000a9c:	18c000ef          	jal	80000c28 <acquire>
  r->next = kmem.freelist;
    80000aa0:	01893783          	ld	a5,24(s2)
    80000aa4:	e09c                	sd	a5,0(s1)
  kmem.freelist = r;
    80000aa6:	00993c23          	sd	s1,24(s2)
  release(&kmem.lock);
    80000aaa:	854a                	mv	a0,s2
    80000aac:	210000ef          	jal	80000cbc <release>
}
    80000ab0:	60e2                	ld	ra,24(sp)
    80000ab2:	6442                	ld	s0,16(sp)
    80000ab4:	64a2                	ld	s1,8(sp)
    80000ab6:	6902                	ld	s2,0(sp)
    80000ab8:	6105                	addi	sp,sp,32
    80000aba:	8082                	ret
    panic("kfree");
    80000abc:	00006517          	auipc	a0,0x6
    80000ac0:	57c50513          	addi	a0,a0,1404 # 80007038 <etext+0x38>
    80000ac4:	d61ff0ef          	jal	80000824 <panic>

0000000080000ac8 <freerange>:
{
    80000ac8:	7179                	addi	sp,sp,-48
    80000aca:	f406                	sd	ra,40(sp)
    80000acc:	f022                	sd	s0,32(sp)
    80000ace:	ec26                	sd	s1,24(sp)
    80000ad0:	1800                	addi	s0,sp,48
  p = (char*)PGROUNDUP((uint64)pa_start);
    80000ad2:	6785                	lui	a5,0x1
    80000ad4:	fff78713          	addi	a4,a5,-1 # fff <_entry-0x7ffff001>
    80000ad8:	00e504b3          	add	s1,a0,a4
    80000adc:	777d                	lui	a4,0xfffff
    80000ade:	8cf9                	and	s1,s1,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000ae0:	94be                	add	s1,s1,a5
    80000ae2:	0295e263          	bltu	a1,s1,80000b06 <freerange+0x3e>
    80000ae6:	e84a                	sd	s2,16(sp)
    80000ae8:	e44e                	sd	s3,8(sp)
    80000aea:	e052                	sd	s4,0(sp)
    80000aec:	892e                	mv	s2,a1
    kfree(p);
    80000aee:	8a3a                	mv	s4,a4
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000af0:	89be                	mv	s3,a5
    kfree(p);
    80000af2:	01448533          	add	a0,s1,s4
    80000af6:	f67ff0ef          	jal	80000a5c <kfree>
  for(; p + PGSIZE <= (char*)pa_end; p += PGSIZE)
    80000afa:	94ce                	add	s1,s1,s3
    80000afc:	fe997be3          	bgeu	s2,s1,80000af2 <freerange+0x2a>
    80000b00:	6942                	ld	s2,16(sp)
    80000b02:	69a2                	ld	s3,8(sp)
    80000b04:	6a02                	ld	s4,0(sp)
}
    80000b06:	70a2                	ld	ra,40(sp)
    80000b08:	7402                	ld	s0,32(sp)
    80000b0a:	64e2                	ld	s1,24(sp)
    80000b0c:	6145                	addi	sp,sp,48
    80000b0e:	8082                	ret

0000000080000b10 <kinit>:
{
    80000b10:	1141                	addi	sp,sp,-16
    80000b12:	e406                	sd	ra,8(sp)
    80000b14:	e022                	sd	s0,0(sp)
    80000b16:	0800                	addi	s0,sp,16
  initlock(&kmem.lock, "kmem");
    80000b18:	00006597          	auipc	a1,0x6
    80000b1c:	52858593          	addi	a1,a1,1320 # 80007040 <etext+0x40>
    80000b20:	0000f517          	auipc	a0,0xf
    80000b24:	df850513          	addi	a0,a0,-520 # 8000f918 <kmem>
    80000b28:	076000ef          	jal	80000b9e <initlock>
  freerange(end, (void*)PHYSTOP);
    80000b2c:	45c5                	li	a1,17
    80000b2e:	05ee                	slli	a1,a1,0x1b
    80000b30:	0002a517          	auipc	a0,0x2a
    80000b34:	61850513          	addi	a0,a0,1560 # 8002b148 <end>
    80000b38:	f91ff0ef          	jal	80000ac8 <freerange>
}
    80000b3c:	60a2                	ld	ra,8(sp)
    80000b3e:	6402                	ld	s0,0(sp)
    80000b40:	0141                	addi	sp,sp,16
    80000b42:	8082                	ret

0000000080000b44 <kalloc>:
// Allocate one 4096-byte page of physical memory.
// Returns a pointer that the kernel can use.
// Returns 0 if the memory cannot be allocated.
void *
kalloc(void)
{
    80000b44:	1101                	addi	sp,sp,-32
    80000b46:	ec06                	sd	ra,24(sp)
    80000b48:	e822                	sd	s0,16(sp)
    80000b4a:	e426                	sd	s1,8(sp)
    80000b4c:	1000                	addi	s0,sp,32
  struct run *r;

  acquire(&kmem.lock);
    80000b4e:	0000f517          	auipc	a0,0xf
    80000b52:	dca50513          	addi	a0,a0,-566 # 8000f918 <kmem>
    80000b56:	0d2000ef          	jal	80000c28 <acquire>
  r = kmem.freelist;
    80000b5a:	0000f497          	auipc	s1,0xf
    80000b5e:	dd64b483          	ld	s1,-554(s1) # 8000f930 <kmem+0x18>
  if(r)
    80000b62:	c49d                	beqz	s1,80000b90 <kalloc+0x4c>
    kmem.freelist = r->next;
    80000b64:	609c                	ld	a5,0(s1)
    80000b66:	0000f717          	auipc	a4,0xf
    80000b6a:	dcf73523          	sd	a5,-566(a4) # 8000f930 <kmem+0x18>
  release(&kmem.lock);
    80000b6e:	0000f517          	auipc	a0,0xf
    80000b72:	daa50513          	addi	a0,a0,-598 # 8000f918 <kmem>
    80000b76:	146000ef          	jal	80000cbc <release>

  if(r)
    memset((char*)r, 5, PGSIZE); // fill with junk
    80000b7a:	6605                	lui	a2,0x1
    80000b7c:	4595                	li	a1,5
    80000b7e:	8526                	mv	a0,s1
    80000b80:	178000ef          	jal	80000cf8 <memset>
  return (void*)r;
}
    80000b84:	8526                	mv	a0,s1
    80000b86:	60e2                	ld	ra,24(sp)
    80000b88:	6442                	ld	s0,16(sp)
    80000b8a:	64a2                	ld	s1,8(sp)
    80000b8c:	6105                	addi	sp,sp,32
    80000b8e:	8082                	ret
  release(&kmem.lock);
    80000b90:	0000f517          	auipc	a0,0xf
    80000b94:	d8850513          	addi	a0,a0,-632 # 8000f918 <kmem>
    80000b98:	124000ef          	jal	80000cbc <release>
  if(r)
    80000b9c:	b7e5                	j	80000b84 <kalloc+0x40>

0000000080000b9e <initlock>:
#include "proc.h"
#include "defs.h"

void
initlock(struct spinlock *lk, char *name)
{
    80000b9e:	1141                	addi	sp,sp,-16
    80000ba0:	e406                	sd	ra,8(sp)
    80000ba2:	e022                	sd	s0,0(sp)
    80000ba4:	0800                	addi	s0,sp,16
  lk->name = name;
    80000ba6:	e50c                	sd	a1,8(a0)
  lk->locked = 0;
    80000ba8:	00052023          	sw	zero,0(a0)
  lk->cpu = 0;
    80000bac:	00053823          	sd	zero,16(a0)
}
    80000bb0:	60a2                	ld	ra,8(sp)
    80000bb2:	6402                	ld	s0,0(sp)
    80000bb4:	0141                	addi	sp,sp,16
    80000bb6:	8082                	ret

0000000080000bb8 <holding>:
// Interrupts must be off.
int
holding(struct spinlock *lk)
{
  int r;
  r = (lk->locked && lk->cpu == mycpu());
    80000bb8:	411c                	lw	a5,0(a0)
    80000bba:	e399                	bnez	a5,80000bc0 <holding+0x8>
    80000bbc:	4501                	li	a0,0
  return r;
}
    80000bbe:	8082                	ret
{
    80000bc0:	1101                	addi	sp,sp,-32
    80000bc2:	ec06                	sd	ra,24(sp)
    80000bc4:	e822                	sd	s0,16(sp)
    80000bc6:	e426                	sd	s1,8(sp)
    80000bc8:	1000                	addi	s0,sp,32
  r = (lk->locked && lk->cpu == mycpu());
    80000bca:	691c                	ld	a5,16(a0)
    80000bcc:	84be                	mv	s1,a5
    80000bce:	659000ef          	jal	80001a26 <mycpu>
    80000bd2:	40a48533          	sub	a0,s1,a0
    80000bd6:	00153513          	seqz	a0,a0
}
    80000bda:	60e2                	ld	ra,24(sp)
    80000bdc:	6442                	ld	s0,16(sp)
    80000bde:	64a2                	ld	s1,8(sp)
    80000be0:	6105                	addi	sp,sp,32
    80000be2:	8082                	ret

0000000080000be4 <push_off>:
// it takes two pop_off()s to undo two push_off()s.  Also, if interrupts
// are initially off, then push_off, pop_off leaves them off.

void
push_off(void)
{
    80000be4:	1101                	addi	sp,sp,-32
    80000be6:	ec06                	sd	ra,24(sp)
    80000be8:	e822                	sd	s0,16(sp)
    80000bea:	e426                	sd	s1,8(sp)
    80000bec:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000bee:	100027f3          	csrr	a5,sstatus
    80000bf2:	84be                	mv	s1,a5
    80000bf4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80000bf8:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000bfa:	10079073          	csrw	sstatus,a5

  // disable interrupts to prevent an involuntary context
  // switch while using mycpu().
  intr_off();

  if(mycpu()->noff == 0)
    80000bfe:	629000ef          	jal	80001a26 <mycpu>
    80000c02:	5d3c                	lw	a5,120(a0)
    80000c04:	cb99                	beqz	a5,80000c1a <push_off+0x36>
    mycpu()->intena = old;
  mycpu()->noff += 1;
    80000c06:	621000ef          	jal	80001a26 <mycpu>
    80000c0a:	5d3c                	lw	a5,120(a0)
    80000c0c:	2785                	addiw	a5,a5,1
    80000c0e:	dd3c                	sw	a5,120(a0)
}
    80000c10:	60e2                	ld	ra,24(sp)
    80000c12:	6442                	ld	s0,16(sp)
    80000c14:	64a2                	ld	s1,8(sp)
    80000c16:	6105                	addi	sp,sp,32
    80000c18:	8082                	ret
    mycpu()->intena = old;
    80000c1a:	60d000ef          	jal	80001a26 <mycpu>
  return (x & SSTATUS_SIE) != 0;
    80000c1e:	0014d793          	srli	a5,s1,0x1
    80000c22:	8b85                	andi	a5,a5,1
    80000c24:	dd7c                	sw	a5,124(a0)
    80000c26:	b7c5                	j	80000c06 <push_off+0x22>

0000000080000c28 <acquire>:
{
    80000c28:	1101                	addi	sp,sp,-32
    80000c2a:	ec06                	sd	ra,24(sp)
    80000c2c:	e822                	sd	s0,16(sp)
    80000c2e:	e426                	sd	s1,8(sp)
    80000c30:	1000                	addi	s0,sp,32
    80000c32:	84aa                	mv	s1,a0
  push_off(); // disable interrupts to avoid deadlock.
    80000c34:	fb1ff0ef          	jal	80000be4 <push_off>
  if(holding(lk))
    80000c38:	8526                	mv	a0,s1
    80000c3a:	f7fff0ef          	jal	80000bb8 <holding>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c3e:	4705                	li	a4,1
  if(holding(lk))
    80000c40:	e105                	bnez	a0,80000c60 <acquire+0x38>
  while(__sync_lock_test_and_set(&lk->locked, 1) != 0)
    80000c42:	87ba                	mv	a5,a4
    80000c44:	0cf4a7af          	amoswap.w.aq	a5,a5,(s1)
    80000c48:	2781                	sext.w	a5,a5
    80000c4a:	ffe5                	bnez	a5,80000c42 <acquire+0x1a>
  __sync_synchronize();
    80000c4c:	0330000f          	fence	rw,rw
  lk->cpu = mycpu();
    80000c50:	5d7000ef          	jal	80001a26 <mycpu>
    80000c54:	e888                	sd	a0,16(s1)
}
    80000c56:	60e2                	ld	ra,24(sp)
    80000c58:	6442                	ld	s0,16(sp)
    80000c5a:	64a2                	ld	s1,8(sp)
    80000c5c:	6105                	addi	sp,sp,32
    80000c5e:	8082                	ret
    panic("acquire");
    80000c60:	00006517          	auipc	a0,0x6
    80000c64:	3e850513          	addi	a0,a0,1000 # 80007048 <etext+0x48>
    80000c68:	bbdff0ef          	jal	80000824 <panic>

0000000080000c6c <pop_off>:

void
pop_off(void)
{
    80000c6c:	1141                	addi	sp,sp,-16
    80000c6e:	e406                	sd	ra,8(sp)
    80000c70:	e022                	sd	s0,0(sp)
    80000c72:	0800                	addi	s0,sp,16
  struct cpu *c = mycpu();
    80000c74:	5b3000ef          	jal	80001a26 <mycpu>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c78:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80000c7c:	8b89                	andi	a5,a5,2
  if(intr_get())
    80000c7e:	e39d                	bnez	a5,80000ca4 <pop_off+0x38>
    panic("pop_off - interruptible");
  if(c->noff < 1)
    80000c80:	5d3c                	lw	a5,120(a0)
    80000c82:	02f05763          	blez	a5,80000cb0 <pop_off+0x44>
    panic("pop_off");
  c->noff -= 1;
    80000c86:	37fd                	addiw	a5,a5,-1
    80000c88:	dd3c                	sw	a5,120(a0)
  if(c->noff == 0 && c->intena)
    80000c8a:	eb89                	bnez	a5,80000c9c <pop_off+0x30>
    80000c8c:	5d7c                	lw	a5,124(a0)
    80000c8e:	c799                	beqz	a5,80000c9c <pop_off+0x30>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80000c90:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80000c94:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80000c98:	10079073          	csrw	sstatus,a5
    intr_on();
}
    80000c9c:	60a2                	ld	ra,8(sp)
    80000c9e:	6402                	ld	s0,0(sp)
    80000ca0:	0141                	addi	sp,sp,16
    80000ca2:	8082                	ret
    panic("pop_off - interruptible");
    80000ca4:	00006517          	auipc	a0,0x6
    80000ca8:	3ac50513          	addi	a0,a0,940 # 80007050 <etext+0x50>
    80000cac:	b79ff0ef          	jal	80000824 <panic>
    panic("pop_off");
    80000cb0:	00006517          	auipc	a0,0x6
    80000cb4:	3b850513          	addi	a0,a0,952 # 80007068 <etext+0x68>
    80000cb8:	b6dff0ef          	jal	80000824 <panic>

0000000080000cbc <release>:
{
    80000cbc:	1101                	addi	sp,sp,-32
    80000cbe:	ec06                	sd	ra,24(sp)
    80000cc0:	e822                	sd	s0,16(sp)
    80000cc2:	e426                	sd	s1,8(sp)
    80000cc4:	1000                	addi	s0,sp,32
    80000cc6:	84aa                	mv	s1,a0
  if(!holding(lk))
    80000cc8:	ef1ff0ef          	jal	80000bb8 <holding>
    80000ccc:	c105                	beqz	a0,80000cec <release+0x30>
  lk->cpu = 0;
    80000cce:	0004b823          	sd	zero,16(s1)
  __sync_synchronize();
    80000cd2:	0330000f          	fence	rw,rw
  __sync_lock_release(&lk->locked);
    80000cd6:	0310000f          	fence	rw,w
    80000cda:	0004a023          	sw	zero,0(s1)
  pop_off();
    80000cde:	f8fff0ef          	jal	80000c6c <pop_off>
}
    80000ce2:	60e2                	ld	ra,24(sp)
    80000ce4:	6442                	ld	s0,16(sp)
    80000ce6:	64a2                	ld	s1,8(sp)
    80000ce8:	6105                	addi	sp,sp,32
    80000cea:	8082                	ret
    panic("release");
    80000cec:	00006517          	auipc	a0,0x6
    80000cf0:	38450513          	addi	a0,a0,900 # 80007070 <etext+0x70>
    80000cf4:	b31ff0ef          	jal	80000824 <panic>

0000000080000cf8 <memset>:
#include "types.h"

void*
memset(void *dst, int c, uint n)
{
    80000cf8:	1141                	addi	sp,sp,-16
    80000cfa:	e406                	sd	ra,8(sp)
    80000cfc:	e022                	sd	s0,0(sp)
    80000cfe:	0800                	addi	s0,sp,16
  char *cdst = (char *) dst;
  int i;
  for(i = 0; i < n; i++){
    80000d00:	ca19                	beqz	a2,80000d16 <memset+0x1e>
    80000d02:	87aa                	mv	a5,a0
    80000d04:	1602                	slli	a2,a2,0x20
    80000d06:	9201                	srli	a2,a2,0x20
    80000d08:	00a60733          	add	a4,a2,a0
    cdst[i] = c;
    80000d0c:	00b78023          	sb	a1,0(a5)
  for(i = 0; i < n; i++){
    80000d10:	0785                	addi	a5,a5,1
    80000d12:	fee79de3          	bne	a5,a4,80000d0c <memset+0x14>
  }
  return dst;
}
    80000d16:	60a2                	ld	ra,8(sp)
    80000d18:	6402                	ld	s0,0(sp)
    80000d1a:	0141                	addi	sp,sp,16
    80000d1c:	8082                	ret

0000000080000d1e <memcmp>:

int
memcmp(const void *v1, const void *v2, uint n)
{
    80000d1e:	1141                	addi	sp,sp,-16
    80000d20:	e406                	sd	ra,8(sp)
    80000d22:	e022                	sd	s0,0(sp)
    80000d24:	0800                	addi	s0,sp,16
  const uchar *s1, *s2;

  s1 = v1;
  s2 = v2;
  while(n-- > 0){
    80000d26:	c61d                	beqz	a2,80000d54 <memcmp+0x36>
    80000d28:	1602                	slli	a2,a2,0x20
    80000d2a:	9201                	srli	a2,a2,0x20
    80000d2c:	00c506b3          	add	a3,a0,a2
    if(*s1 != *s2)
    80000d30:	00054783          	lbu	a5,0(a0)
    80000d34:	0005c703          	lbu	a4,0(a1)
    80000d38:	00e79863          	bne	a5,a4,80000d48 <memcmp+0x2a>
      return *s1 - *s2;
    s1++, s2++;
    80000d3c:	0505                	addi	a0,a0,1
    80000d3e:	0585                	addi	a1,a1,1
  while(n-- > 0){
    80000d40:	fed518e3          	bne	a0,a3,80000d30 <memcmp+0x12>
  }

  return 0;
    80000d44:	4501                	li	a0,0
    80000d46:	a019                	j	80000d4c <memcmp+0x2e>
      return *s1 - *s2;
    80000d48:	40e7853b          	subw	a0,a5,a4
}
    80000d4c:	60a2                	ld	ra,8(sp)
    80000d4e:	6402                	ld	s0,0(sp)
    80000d50:	0141                	addi	sp,sp,16
    80000d52:	8082                	ret
  return 0;
    80000d54:	4501                	li	a0,0
    80000d56:	bfdd                	j	80000d4c <memcmp+0x2e>

0000000080000d58 <memmove>:

void*
memmove(void *dst, const void *src, uint n)
{
    80000d58:	1141                	addi	sp,sp,-16
    80000d5a:	e406                	sd	ra,8(sp)
    80000d5c:	e022                	sd	s0,0(sp)
    80000d5e:	0800                	addi	s0,sp,16
  const char *s;
  char *d;

  if(n == 0)
    80000d60:	c205                	beqz	a2,80000d80 <memmove+0x28>
    return dst;
  
  s = src;
  d = dst;
  if(s < d && s + n > d){
    80000d62:	02a5e363          	bltu	a1,a0,80000d88 <memmove+0x30>
    s += n;
    d += n;
    while(n-- > 0)
      *--d = *--s;
  } else
    while(n-- > 0)
    80000d66:	1602                	slli	a2,a2,0x20
    80000d68:	9201                	srli	a2,a2,0x20
    80000d6a:	00c587b3          	add	a5,a1,a2
{
    80000d6e:	872a                	mv	a4,a0
      *d++ = *s++;
    80000d70:	0585                	addi	a1,a1,1
    80000d72:	0705                	addi	a4,a4,1
    80000d74:	fff5c683          	lbu	a3,-1(a1)
    80000d78:	fed70fa3          	sb	a3,-1(a4)
    while(n-- > 0)
    80000d7c:	feb79ae3          	bne	a5,a1,80000d70 <memmove+0x18>

  return dst;
}
    80000d80:	60a2                	ld	ra,8(sp)
    80000d82:	6402                	ld	s0,0(sp)
    80000d84:	0141                	addi	sp,sp,16
    80000d86:	8082                	ret
  if(s < d && s + n > d){
    80000d88:	02061693          	slli	a3,a2,0x20
    80000d8c:	9281                	srli	a3,a3,0x20
    80000d8e:	00d58733          	add	a4,a1,a3
    80000d92:	fce57ae3          	bgeu	a0,a4,80000d66 <memmove+0xe>
    d += n;
    80000d96:	96aa                	add	a3,a3,a0
    while(n-- > 0)
    80000d98:	fff6079b          	addiw	a5,a2,-1 # fff <_entry-0x7ffff001>
    80000d9c:	1782                	slli	a5,a5,0x20
    80000d9e:	9381                	srli	a5,a5,0x20
    80000da0:	fff7c793          	not	a5,a5
    80000da4:	97ba                	add	a5,a5,a4
      *--d = *--s;
    80000da6:	177d                	addi	a4,a4,-1
    80000da8:	16fd                	addi	a3,a3,-1
    80000daa:	00074603          	lbu	a2,0(a4)
    80000dae:	00c68023          	sb	a2,0(a3)
    while(n-- > 0)
    80000db2:	fee79ae3          	bne	a5,a4,80000da6 <memmove+0x4e>
    80000db6:	b7e9                	j	80000d80 <memmove+0x28>

0000000080000db8 <memcpy>:

// memcpy exists to placate GCC.  Use memmove.
void*
memcpy(void *dst, const void *src, uint n)
{
    80000db8:	1141                	addi	sp,sp,-16
    80000dba:	e406                	sd	ra,8(sp)
    80000dbc:	e022                	sd	s0,0(sp)
    80000dbe:	0800                	addi	s0,sp,16
  return memmove(dst, src, n);
    80000dc0:	f99ff0ef          	jal	80000d58 <memmove>
}
    80000dc4:	60a2                	ld	ra,8(sp)
    80000dc6:	6402                	ld	s0,0(sp)
    80000dc8:	0141                	addi	sp,sp,16
    80000dca:	8082                	ret

0000000080000dcc <strncmp>:

int
strncmp(const char *p, const char *q, uint n)
{
    80000dcc:	1141                	addi	sp,sp,-16
    80000dce:	e406                	sd	ra,8(sp)
    80000dd0:	e022                	sd	s0,0(sp)
    80000dd2:	0800                	addi	s0,sp,16
  while(n > 0 && *p && *p == *q)
    80000dd4:	ce11                	beqz	a2,80000df0 <strncmp+0x24>
    80000dd6:	00054783          	lbu	a5,0(a0)
    80000dda:	cf89                	beqz	a5,80000df4 <strncmp+0x28>
    80000ddc:	0005c703          	lbu	a4,0(a1)
    80000de0:	00f71a63          	bne	a4,a5,80000df4 <strncmp+0x28>
    n--, p++, q++;
    80000de4:	367d                	addiw	a2,a2,-1
    80000de6:	0505                	addi	a0,a0,1
    80000de8:	0585                	addi	a1,a1,1
  while(n > 0 && *p && *p == *q)
    80000dea:	f675                	bnez	a2,80000dd6 <strncmp+0xa>
  if(n == 0)
    return 0;
    80000dec:	4501                	li	a0,0
    80000dee:	a801                	j	80000dfe <strncmp+0x32>
    80000df0:	4501                	li	a0,0
    80000df2:	a031                	j	80000dfe <strncmp+0x32>
  return (uchar)*p - (uchar)*q;
    80000df4:	00054503          	lbu	a0,0(a0)
    80000df8:	0005c783          	lbu	a5,0(a1)
    80000dfc:	9d1d                	subw	a0,a0,a5
}
    80000dfe:	60a2                	ld	ra,8(sp)
    80000e00:	6402                	ld	s0,0(sp)
    80000e02:	0141                	addi	sp,sp,16
    80000e04:	8082                	ret

0000000080000e06 <strncpy>:

char*
strncpy(char *s, const char *t, int n)
{
    80000e06:	1141                	addi	sp,sp,-16
    80000e08:	e406                	sd	ra,8(sp)
    80000e0a:	e022                	sd	s0,0(sp)
    80000e0c:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  while(n-- > 0 && (*s++ = *t++) != 0)
    80000e0e:	87aa                	mv	a5,a0
    80000e10:	a011                	j	80000e14 <strncpy+0xe>
    80000e12:	8636                	mv	a2,a3
    80000e14:	02c05863          	blez	a2,80000e44 <strncpy+0x3e>
    80000e18:	fff6069b          	addiw	a3,a2,-1
    80000e1c:	8836                	mv	a6,a3
    80000e1e:	0785                	addi	a5,a5,1
    80000e20:	0005c703          	lbu	a4,0(a1)
    80000e24:	fee78fa3          	sb	a4,-1(a5)
    80000e28:	0585                	addi	a1,a1,1
    80000e2a:	f765                	bnez	a4,80000e12 <strncpy+0xc>
    ;
  while(n-- > 0)
    80000e2c:	873e                	mv	a4,a5
    80000e2e:	01005b63          	blez	a6,80000e44 <strncpy+0x3e>
    80000e32:	9fb1                	addw	a5,a5,a2
    80000e34:	37fd                	addiw	a5,a5,-1
    *s++ = 0;
    80000e36:	0705                	addi	a4,a4,1
    80000e38:	fe070fa3          	sb	zero,-1(a4)
  while(n-- > 0)
    80000e3c:	40e786bb          	subw	a3,a5,a4
    80000e40:	fed04be3          	bgtz	a3,80000e36 <strncpy+0x30>
  return os;
}
    80000e44:	60a2                	ld	ra,8(sp)
    80000e46:	6402                	ld	s0,0(sp)
    80000e48:	0141                	addi	sp,sp,16
    80000e4a:	8082                	ret

0000000080000e4c <safestrcpy>:

// Like strncpy but guaranteed to NUL-terminate.
char*
safestrcpy(char *s, const char *t, int n)
{
    80000e4c:	1141                	addi	sp,sp,-16
    80000e4e:	e406                	sd	ra,8(sp)
    80000e50:	e022                	sd	s0,0(sp)
    80000e52:	0800                	addi	s0,sp,16
  char *os;

  os = s;
  if(n <= 0)
    80000e54:	02c05363          	blez	a2,80000e7a <safestrcpy+0x2e>
    80000e58:	fff6069b          	addiw	a3,a2,-1
    80000e5c:	1682                	slli	a3,a3,0x20
    80000e5e:	9281                	srli	a3,a3,0x20
    80000e60:	96ae                	add	a3,a3,a1
    80000e62:	87aa                	mv	a5,a0
    return os;
  while(--n > 0 && (*s++ = *t++) != 0)
    80000e64:	00d58963          	beq	a1,a3,80000e76 <safestrcpy+0x2a>
    80000e68:	0585                	addi	a1,a1,1
    80000e6a:	0785                	addi	a5,a5,1
    80000e6c:	fff5c703          	lbu	a4,-1(a1)
    80000e70:	fee78fa3          	sb	a4,-1(a5)
    80000e74:	fb65                	bnez	a4,80000e64 <safestrcpy+0x18>
    ;
  *s = 0;
    80000e76:	00078023          	sb	zero,0(a5)
  return os;
}
    80000e7a:	60a2                	ld	ra,8(sp)
    80000e7c:	6402                	ld	s0,0(sp)
    80000e7e:	0141                	addi	sp,sp,16
    80000e80:	8082                	ret

0000000080000e82 <strlen>:

int
strlen(const char *s)
{
    80000e82:	1141                	addi	sp,sp,-16
    80000e84:	e406                	sd	ra,8(sp)
    80000e86:	e022                	sd	s0,0(sp)
    80000e88:	0800                	addi	s0,sp,16
  int n;

  for(n = 0; s[n]; n++)
    80000e8a:	00054783          	lbu	a5,0(a0)
    80000e8e:	cf91                	beqz	a5,80000eaa <strlen+0x28>
    80000e90:	00150793          	addi	a5,a0,1
    80000e94:	86be                	mv	a3,a5
    80000e96:	0785                	addi	a5,a5,1
    80000e98:	fff7c703          	lbu	a4,-1(a5)
    80000e9c:	ff65                	bnez	a4,80000e94 <strlen+0x12>
    80000e9e:	40a6853b          	subw	a0,a3,a0
    ;
  return n;
}
    80000ea2:	60a2                	ld	ra,8(sp)
    80000ea4:	6402                	ld	s0,0(sp)
    80000ea6:	0141                	addi	sp,sp,16
    80000ea8:	8082                	ret
  for(n = 0; s[n]; n++)
    80000eaa:	4501                	li	a0,0
    80000eac:	bfdd                	j	80000ea2 <strlen+0x20>

0000000080000eae <main>:
volatile static int started = 0;

// start() jumps here in supervisor mode on all CPUs.
void
main()
{
    80000eae:	1141                	addi	sp,sp,-16
    80000eb0:	e406                	sd	ra,8(sp)
    80000eb2:	e022                	sd	s0,0(sp)
    80000eb4:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80000eb6:	35d000ef          	jal	80001a12 <cpuid>
    virtio_disk_init(); // emulated hard disk
    userinit();      // first user process
    __sync_synchronize();
    started = 1;
  } else {
    while(started == 0)
    80000eba:	00007717          	auipc	a4,0x7
    80000ebe:	96670713          	addi	a4,a4,-1690 # 80007820 <started>
  if(cpuid() == 0){
    80000ec2:	c51d                	beqz	a0,80000ef0 <main+0x42>
    while(started == 0)
    80000ec4:	431c                	lw	a5,0(a4)
    80000ec6:	2781                	sext.w	a5,a5
    80000ec8:	dff5                	beqz	a5,80000ec4 <main+0x16>
      ;
    __sync_synchronize();
    80000eca:	0330000f          	fence	rw,rw
    printf("hart %d starting\n", cpuid());
    80000ece:	345000ef          	jal	80001a12 <cpuid>
    80000ed2:	85aa                	mv	a1,a0
    80000ed4:	00006517          	auipc	a0,0x6
    80000ed8:	1c450513          	addi	a0,a0,452 # 80007098 <etext+0x98>
    80000edc:	e1eff0ef          	jal	800004fa <printf>
    kvminithart();    // turn on paging
    80000ee0:	080000ef          	jal	80000f60 <kvminithart>
    trapinithart();   // install kernel trap vector
    80000ee4:	706010ef          	jal	800025ea <trapinithart>
    plicinithart();   // ask PLIC for device interrupts
    80000ee8:	6f0040ef          	jal	800055d8 <plicinithart>
  }

  scheduler();        
    80000eec:	044010ef          	jal	80001f30 <scheduler>
    consoleinit();
    80000ef0:	d30ff0ef          	jal	80000420 <consoleinit>
    printfinit();
    80000ef4:	96dff0ef          	jal	80000860 <printfinit>
    printf("\n");
    80000ef8:	00006517          	auipc	a0,0x6
    80000efc:	18050513          	addi	a0,a0,384 # 80007078 <etext+0x78>
    80000f00:	dfaff0ef          	jal	800004fa <printf>
    printf("xv6 kernel is booting\n");
    80000f04:	00006517          	auipc	a0,0x6
    80000f08:	17c50513          	addi	a0,a0,380 # 80007080 <etext+0x80>
    80000f0c:	deeff0ef          	jal	800004fa <printf>
    printf("\n");
    80000f10:	00006517          	auipc	a0,0x6
    80000f14:	16850513          	addi	a0,a0,360 # 80007078 <etext+0x78>
    80000f18:	de2ff0ef          	jal	800004fa <printf>
    kinit();         // physical page allocator
    80000f1c:	bf5ff0ef          	jal	80000b10 <kinit>
    kvminit();       // create kernel page table
    80000f20:	2cc000ef          	jal	800011ec <kvminit>
    kvminithart();   // turn on paging
    80000f24:	03c000ef          	jal	80000f60 <kvminithart>
    procinit();      // process table
    80000f28:	257000ef          	jal	8000197e <procinit>
    trapinit();      // trap vectors
    80000f2c:	69a010ef          	jal	800025c6 <trapinit>
    trapinithart();  // install kernel trap vector
    80000f30:	6ba010ef          	jal	800025ea <trapinithart>
    plicinit();      // set up interrupt controller
    80000f34:	68a040ef          	jal	800055be <plicinit>
    plicinithart();  // ask PLIC for device interrupts
    80000f38:	6a0040ef          	jal	800055d8 <plicinithart>
    binit();         // buffer cache
    80000f3c:	551010ef          	jal	80002c8c <binit>
    iinit();         // inode table
    80000f40:	2a2020ef          	jal	800031e2 <iinit>
    fileinit();      // file table
    80000f44:	1ce030ef          	jal	80004112 <fileinit>
    virtio_disk_init(); // emulated hard disk
    80000f48:	780040ef          	jal	800056c8 <virtio_disk_init>
    userinit();      // first user process
    80000f4c:	5df000ef          	jal	80001d2a <userinit>
    __sync_synchronize();
    80000f50:	0330000f          	fence	rw,rw
    started = 1;
    80000f54:	4785                	li	a5,1
    80000f56:	00007717          	auipc	a4,0x7
    80000f5a:	8cf72523          	sw	a5,-1846(a4) # 80007820 <started>
    80000f5e:	b779                	j	80000eec <main+0x3e>

0000000080000f60 <kvminithart>:

// Switch the current CPU's h/w page table register to
// the kernel's page table, and enable paging.
void
kvminithart()
{
    80000f60:	1141                	addi	sp,sp,-16
    80000f62:	e406                	sd	ra,8(sp)
    80000f64:	e022                	sd	s0,0(sp)
    80000f66:	0800                	addi	s0,sp,16
// flush the TLB.
static inline void
sfence_vma()
{
  // the zero, zero means flush all TLB entries.
  asm volatile("sfence.vma zero, zero");
    80000f68:	12000073          	sfence.vma
  // wait for any previous writes to the page table memory to finish.
  sfence_vma();

  w_satp(MAKE_SATP(kernel_pagetable));
    80000f6c:	00007797          	auipc	a5,0x7
    80000f70:	8bc7b783          	ld	a5,-1860(a5) # 80007828 <kernel_pagetable>
    80000f74:	83b1                	srli	a5,a5,0xc
    80000f76:	577d                	li	a4,-1
    80000f78:	177e                	slli	a4,a4,0x3f
    80000f7a:	8fd9                	or	a5,a5,a4
  asm volatile("csrw satp, %0" : : "r" (x));
    80000f7c:	18079073          	csrw	satp,a5
  asm volatile("sfence.vma zero, zero");
    80000f80:	12000073          	sfence.vma

  // flush stale entries from the TLB.
  sfence_vma();
}
    80000f84:	60a2                	ld	ra,8(sp)
    80000f86:	6402                	ld	s0,0(sp)
    80000f88:	0141                	addi	sp,sp,16
    80000f8a:	8082                	ret

0000000080000f8c <walk>:
//   21..29 -- 9 bits of level-1 index.
//   12..20 -- 9 bits of level-0 index.
//    0..11 -- 12 bits of byte offset within the page.
pte_t *
walk(pagetable_t pagetable, uint64 va, int alloc)
{
    80000f8c:	7139                	addi	sp,sp,-64
    80000f8e:	fc06                	sd	ra,56(sp)
    80000f90:	f822                	sd	s0,48(sp)
    80000f92:	f426                	sd	s1,40(sp)
    80000f94:	f04a                	sd	s2,32(sp)
    80000f96:	ec4e                	sd	s3,24(sp)
    80000f98:	e852                	sd	s4,16(sp)
    80000f9a:	e456                	sd	s5,8(sp)
    80000f9c:	e05a                	sd	s6,0(sp)
    80000f9e:	0080                	addi	s0,sp,64
    80000fa0:	84aa                	mv	s1,a0
    80000fa2:	89ae                	mv	s3,a1
    80000fa4:	8b32                	mv	s6,a2
  if(va >= MAXVA)
    80000fa6:	57fd                	li	a5,-1
    80000fa8:	83e9                	srli	a5,a5,0x1a
    80000faa:	4a79                	li	s4,30
    panic("walk");

  for(int level = 2; level > 0; level--) {
    80000fac:	4ab1                	li	s5,12
  if(va >= MAXVA)
    80000fae:	04b7e263          	bltu	a5,a1,80000ff2 <walk+0x66>
    pte_t *pte = &pagetable[PX(level, va)];
    80000fb2:	0149d933          	srl	s2,s3,s4
    80000fb6:	1ff97913          	andi	s2,s2,511
    80000fba:	090e                	slli	s2,s2,0x3
    80000fbc:	9926                	add	s2,s2,s1
    if(*pte & PTE_V) {
    80000fbe:	00093483          	ld	s1,0(s2)
    80000fc2:	0014f793          	andi	a5,s1,1
    80000fc6:	cf85                	beqz	a5,80000ffe <walk+0x72>
      pagetable = (pagetable_t)PTE2PA(*pte);
    80000fc8:	80a9                	srli	s1,s1,0xa
    80000fca:	04b2                	slli	s1,s1,0xc
  for(int level = 2; level > 0; level--) {
    80000fcc:	3a5d                	addiw	s4,s4,-9
    80000fce:	ff5a12e3          	bne	s4,s5,80000fb2 <walk+0x26>
        return 0;
      memset(pagetable, 0, PGSIZE);
      *pte = PA2PTE(pagetable) | PTE_V;
    }
  }
  return &pagetable[PX(0, va)];
    80000fd2:	00c9d513          	srli	a0,s3,0xc
    80000fd6:	1ff57513          	andi	a0,a0,511
    80000fda:	050e                	slli	a0,a0,0x3
    80000fdc:	9526                	add	a0,a0,s1
}
    80000fde:	70e2                	ld	ra,56(sp)
    80000fe0:	7442                	ld	s0,48(sp)
    80000fe2:	74a2                	ld	s1,40(sp)
    80000fe4:	7902                	ld	s2,32(sp)
    80000fe6:	69e2                	ld	s3,24(sp)
    80000fe8:	6a42                	ld	s4,16(sp)
    80000fea:	6aa2                	ld	s5,8(sp)
    80000fec:	6b02                	ld	s6,0(sp)
    80000fee:	6121                	addi	sp,sp,64
    80000ff0:	8082                	ret
    panic("walk");
    80000ff2:	00006517          	auipc	a0,0x6
    80000ff6:	0be50513          	addi	a0,a0,190 # 800070b0 <etext+0xb0>
    80000ffa:	82bff0ef          	jal	80000824 <panic>
      if(!alloc || (pagetable = (pde_t*)kalloc()) == 0)
    80000ffe:	020b0263          	beqz	s6,80001022 <walk+0x96>
    80001002:	b43ff0ef          	jal	80000b44 <kalloc>
    80001006:	84aa                	mv	s1,a0
    80001008:	d979                	beqz	a0,80000fde <walk+0x52>
      memset(pagetable, 0, PGSIZE);
    8000100a:	6605                	lui	a2,0x1
    8000100c:	4581                	li	a1,0
    8000100e:	cebff0ef          	jal	80000cf8 <memset>
      *pte = PA2PTE(pagetable) | PTE_V;
    80001012:	00c4d793          	srli	a5,s1,0xc
    80001016:	07aa                	slli	a5,a5,0xa
    80001018:	0017e793          	ori	a5,a5,1
    8000101c:	00f93023          	sd	a5,0(s2)
    80001020:	b775                	j	80000fcc <walk+0x40>
        return 0;
    80001022:	4501                	li	a0,0
    80001024:	bf6d                	j	80000fde <walk+0x52>

0000000080001026 <walkaddr>:
walkaddr(pagetable_t pagetable, uint64 va)
{
  pte_t *pte;
  uint64 pa;

  if(va >= MAXVA)
    80001026:	57fd                	li	a5,-1
    80001028:	83e9                	srli	a5,a5,0x1a
    8000102a:	00b7f463          	bgeu	a5,a1,80001032 <walkaddr+0xc>
    return 0;
    8000102e:	4501                	li	a0,0
    return 0;
  if((*pte & PTE_U) == 0)
    return 0;
  pa = PTE2PA(*pte);
  return pa;
}
    80001030:	8082                	ret
{
    80001032:	1141                	addi	sp,sp,-16
    80001034:	e406                	sd	ra,8(sp)
    80001036:	e022                	sd	s0,0(sp)
    80001038:	0800                	addi	s0,sp,16
  pte = walk(pagetable, va, 0);
    8000103a:	4601                	li	a2,0
    8000103c:	f51ff0ef          	jal	80000f8c <walk>
  if(pte == 0)
    80001040:	c901                	beqz	a0,80001050 <walkaddr+0x2a>
  if((*pte & PTE_V) == 0)
    80001042:	611c                	ld	a5,0(a0)
  if((*pte & PTE_U) == 0)
    80001044:	0117f693          	andi	a3,a5,17
    80001048:	4745                	li	a4,17
    return 0;
    8000104a:	4501                	li	a0,0
  if((*pte & PTE_U) == 0)
    8000104c:	00e68663          	beq	a3,a4,80001058 <walkaddr+0x32>
}
    80001050:	60a2                	ld	ra,8(sp)
    80001052:	6402                	ld	s0,0(sp)
    80001054:	0141                	addi	sp,sp,16
    80001056:	8082                	ret
  pa = PTE2PA(*pte);
    80001058:	83a9                	srli	a5,a5,0xa
    8000105a:	00c79513          	slli	a0,a5,0xc
  return pa;
    8000105e:	bfcd                	j	80001050 <walkaddr+0x2a>

0000000080001060 <mappages>:
// va and size MUST be page-aligned.
// Returns 0 on success, -1 if walk() couldn't
// allocate a needed page-table page.
int
mappages(pagetable_t pagetable, uint64 va, uint64 size, uint64 pa, int perm)
{
    80001060:	715d                	addi	sp,sp,-80
    80001062:	e486                	sd	ra,72(sp)
    80001064:	e0a2                	sd	s0,64(sp)
    80001066:	fc26                	sd	s1,56(sp)
    80001068:	f84a                	sd	s2,48(sp)
    8000106a:	f44e                	sd	s3,40(sp)
    8000106c:	f052                	sd	s4,32(sp)
    8000106e:	ec56                	sd	s5,24(sp)
    80001070:	e85a                	sd	s6,16(sp)
    80001072:	e45e                	sd	s7,8(sp)
    80001074:	0880                	addi	s0,sp,80
  uint64 a, last;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001076:	03459793          	slli	a5,a1,0x34
    8000107a:	eba1                	bnez	a5,800010ca <mappages+0x6a>
    8000107c:	8a2a                	mv	s4,a0
    8000107e:	8aba                	mv	s5,a4
    panic("mappages: va not aligned");

  if((size % PGSIZE) != 0)
    80001080:	03461793          	slli	a5,a2,0x34
    80001084:	eba9                	bnez	a5,800010d6 <mappages+0x76>
    panic("mappages: size not aligned");

  if(size == 0)
    80001086:	ce31                	beqz	a2,800010e2 <mappages+0x82>
    panic("mappages: size");
  
  a = va;
  last = va + size - PGSIZE;
    80001088:	80060613          	addi	a2,a2,-2048 # 800 <_entry-0x7ffff800>
    8000108c:	80060613          	addi	a2,a2,-2048
    80001090:	00b60933          	add	s2,a2,a1
  a = va;
    80001094:	84ae                	mv	s1,a1
  for(;;){
    if((pte = walk(pagetable, a, 1)) == 0)
    80001096:	4b05                	li	s6,1
    80001098:	40b689b3          	sub	s3,a3,a1
    if(*pte & PTE_V)
      panic("mappages: remap");
    *pte = PA2PTE(pa) | perm | PTE_V;
    if(a == last)
      break;
    a += PGSIZE;
    8000109c:	6b85                	lui	s7,0x1
    if((pte = walk(pagetable, a, 1)) == 0)
    8000109e:	865a                	mv	a2,s6
    800010a0:	85a6                	mv	a1,s1
    800010a2:	8552                	mv	a0,s4
    800010a4:	ee9ff0ef          	jal	80000f8c <walk>
    800010a8:	c929                	beqz	a0,800010fa <mappages+0x9a>
    if(*pte & PTE_V)
    800010aa:	611c                	ld	a5,0(a0)
    800010ac:	8b85                	andi	a5,a5,1
    800010ae:	e3a1                	bnez	a5,800010ee <mappages+0x8e>
    *pte = PA2PTE(pa) | perm | PTE_V;
    800010b0:	013487b3          	add	a5,s1,s3
    800010b4:	83b1                	srli	a5,a5,0xc
    800010b6:	07aa                	slli	a5,a5,0xa
    800010b8:	0157e7b3          	or	a5,a5,s5
    800010bc:	0017e793          	ori	a5,a5,1
    800010c0:	e11c                	sd	a5,0(a0)
    if(a == last)
    800010c2:	05248863          	beq	s1,s2,80001112 <mappages+0xb2>
    a += PGSIZE;
    800010c6:	94de                	add	s1,s1,s7
    if((pte = walk(pagetable, a, 1)) == 0)
    800010c8:	bfd9                	j	8000109e <mappages+0x3e>
    panic("mappages: va not aligned");
    800010ca:	00006517          	auipc	a0,0x6
    800010ce:	fee50513          	addi	a0,a0,-18 # 800070b8 <etext+0xb8>
    800010d2:	f52ff0ef          	jal	80000824 <panic>
    panic("mappages: size not aligned");
    800010d6:	00006517          	auipc	a0,0x6
    800010da:	00250513          	addi	a0,a0,2 # 800070d8 <etext+0xd8>
    800010de:	f46ff0ef          	jal	80000824 <panic>
    panic("mappages: size");
    800010e2:	00006517          	auipc	a0,0x6
    800010e6:	01650513          	addi	a0,a0,22 # 800070f8 <etext+0xf8>
    800010ea:	f3aff0ef          	jal	80000824 <panic>
      panic("mappages: remap");
    800010ee:	00006517          	auipc	a0,0x6
    800010f2:	01a50513          	addi	a0,a0,26 # 80007108 <etext+0x108>
    800010f6:	f2eff0ef          	jal	80000824 <panic>
      return -1;
    800010fa:	557d                	li	a0,-1
    pa += PGSIZE;
  }
  return 0;
}
    800010fc:	60a6                	ld	ra,72(sp)
    800010fe:	6406                	ld	s0,64(sp)
    80001100:	74e2                	ld	s1,56(sp)
    80001102:	7942                	ld	s2,48(sp)
    80001104:	79a2                	ld	s3,40(sp)
    80001106:	7a02                	ld	s4,32(sp)
    80001108:	6ae2                	ld	s5,24(sp)
    8000110a:	6b42                	ld	s6,16(sp)
    8000110c:	6ba2                	ld	s7,8(sp)
    8000110e:	6161                	addi	sp,sp,80
    80001110:	8082                	ret
  return 0;
    80001112:	4501                	li	a0,0
    80001114:	b7e5                	j	800010fc <mappages+0x9c>

0000000080001116 <kvmmap>:
{
    80001116:	1141                	addi	sp,sp,-16
    80001118:	e406                	sd	ra,8(sp)
    8000111a:	e022                	sd	s0,0(sp)
    8000111c:	0800                	addi	s0,sp,16
    8000111e:	87b6                	mv	a5,a3
  if(mappages(kpgtbl, va, sz, pa, perm) != 0)
    80001120:	86b2                	mv	a3,a2
    80001122:	863e                	mv	a2,a5
    80001124:	f3dff0ef          	jal	80001060 <mappages>
    80001128:	e509                	bnez	a0,80001132 <kvmmap+0x1c>
}
    8000112a:	60a2                	ld	ra,8(sp)
    8000112c:	6402                	ld	s0,0(sp)
    8000112e:	0141                	addi	sp,sp,16
    80001130:	8082                	ret
    panic("kvmmap");
    80001132:	00006517          	auipc	a0,0x6
    80001136:	fe650513          	addi	a0,a0,-26 # 80007118 <etext+0x118>
    8000113a:	eeaff0ef          	jal	80000824 <panic>

000000008000113e <kvmmake>:
{
    8000113e:	1101                	addi	sp,sp,-32
    80001140:	ec06                	sd	ra,24(sp)
    80001142:	e822                	sd	s0,16(sp)
    80001144:	e426                	sd	s1,8(sp)
    80001146:	1000                	addi	s0,sp,32
  kpgtbl = (pagetable_t) kalloc();
    80001148:	9fdff0ef          	jal	80000b44 <kalloc>
    8000114c:	84aa                	mv	s1,a0
  memset(kpgtbl, 0, PGSIZE);
    8000114e:	6605                	lui	a2,0x1
    80001150:	4581                	li	a1,0
    80001152:	ba7ff0ef          	jal	80000cf8 <memset>
  kvmmap(kpgtbl, UART0, UART0, PGSIZE, PTE_R | PTE_W);
    80001156:	4719                	li	a4,6
    80001158:	6685                	lui	a3,0x1
    8000115a:	10000637          	lui	a2,0x10000
    8000115e:	85b2                	mv	a1,a2
    80001160:	8526                	mv	a0,s1
    80001162:	fb5ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, VIRTIO0, VIRTIO0, PGSIZE, PTE_R | PTE_W);
    80001166:	4719                	li	a4,6
    80001168:	6685                	lui	a3,0x1
    8000116a:	10001637          	lui	a2,0x10001
    8000116e:	85b2                	mv	a1,a2
    80001170:	8526                	mv	a0,s1
    80001172:	fa5ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, PLIC, PLIC, 0x4000000, PTE_R | PTE_W);
    80001176:	4719                	li	a4,6
    80001178:	040006b7          	lui	a3,0x4000
    8000117c:	0c000637          	lui	a2,0xc000
    80001180:	85b2                	mv	a1,a2
    80001182:	8526                	mv	a0,s1
    80001184:	f93ff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, KERNBASE, KERNBASE, (uint64)etext-KERNBASE, PTE_R | PTE_X);
    80001188:	4729                	li	a4,10
    8000118a:	80006697          	auipc	a3,0x80006
    8000118e:	e7668693          	addi	a3,a3,-394 # 7000 <_entry-0x7fff9000>
    80001192:	4605                	li	a2,1
    80001194:	067e                	slli	a2,a2,0x1f
    80001196:	85b2                	mv	a1,a2
    80001198:	8526                	mv	a0,s1
    8000119a:	f7dff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, (uint64)etext, (uint64)etext, PHYSTOP-(uint64)etext, PTE_R | PTE_W);
    8000119e:	4719                	li	a4,6
    800011a0:	00006697          	auipc	a3,0x6
    800011a4:	e6068693          	addi	a3,a3,-416 # 80007000 <etext>
    800011a8:	47c5                	li	a5,17
    800011aa:	07ee                	slli	a5,a5,0x1b
    800011ac:	40d786b3          	sub	a3,a5,a3
    800011b0:	00006617          	auipc	a2,0x6
    800011b4:	e5060613          	addi	a2,a2,-432 # 80007000 <etext>
    800011b8:	85b2                	mv	a1,a2
    800011ba:	8526                	mv	a0,s1
    800011bc:	f5bff0ef          	jal	80001116 <kvmmap>
  kvmmap(kpgtbl, TRAMPOLINE, (uint64)trampoline, PGSIZE, PTE_R | PTE_X);
    800011c0:	4729                	li	a4,10
    800011c2:	6685                	lui	a3,0x1
    800011c4:	00005617          	auipc	a2,0x5
    800011c8:	e3c60613          	addi	a2,a2,-452 # 80006000 <_trampoline>
    800011cc:	040005b7          	lui	a1,0x4000
    800011d0:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    800011d2:	05b2                	slli	a1,a1,0xc
    800011d4:	8526                	mv	a0,s1
    800011d6:	f41ff0ef          	jal	80001116 <kvmmap>
  proc_mapstacks(kpgtbl);
    800011da:	8526                	mv	a0,s1
    800011dc:	720000ef          	jal	800018fc <proc_mapstacks>
}
    800011e0:	8526                	mv	a0,s1
    800011e2:	60e2                	ld	ra,24(sp)
    800011e4:	6442                	ld	s0,16(sp)
    800011e6:	64a2                	ld	s1,8(sp)
    800011e8:	6105                	addi	sp,sp,32
    800011ea:	8082                	ret

00000000800011ec <kvminit>:
{
    800011ec:	1141                	addi	sp,sp,-16
    800011ee:	e406                	sd	ra,8(sp)
    800011f0:	e022                	sd	s0,0(sp)
    800011f2:	0800                	addi	s0,sp,16
  kernel_pagetable = kvmmake();
    800011f4:	f4bff0ef          	jal	8000113e <kvmmake>
    800011f8:	00006797          	auipc	a5,0x6
    800011fc:	62a7b823          	sd	a0,1584(a5) # 80007828 <kernel_pagetable>
}
    80001200:	60a2                	ld	ra,8(sp)
    80001202:	6402                	ld	s0,0(sp)
    80001204:	0141                	addi	sp,sp,16
    80001206:	8082                	ret

0000000080001208 <uvmcreate>:

// create an empty user page table.
// returns 0 if out of memory.
pagetable_t
uvmcreate()
{
    80001208:	1101                	addi	sp,sp,-32
    8000120a:	ec06                	sd	ra,24(sp)
    8000120c:	e822                	sd	s0,16(sp)
    8000120e:	e426                	sd	s1,8(sp)
    80001210:	1000                	addi	s0,sp,32
  pagetable_t pagetable;
  pagetable = (pagetable_t) kalloc();
    80001212:	933ff0ef          	jal	80000b44 <kalloc>
    80001216:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001218:	c509                	beqz	a0,80001222 <uvmcreate+0x1a>
    return 0;
  memset(pagetable, 0, PGSIZE);
    8000121a:	6605                	lui	a2,0x1
    8000121c:	4581                	li	a1,0
    8000121e:	adbff0ef          	jal	80000cf8 <memset>
  return pagetable;
}
    80001222:	8526                	mv	a0,s1
    80001224:	60e2                	ld	ra,24(sp)
    80001226:	6442                	ld	s0,16(sp)
    80001228:	64a2                	ld	s1,8(sp)
    8000122a:	6105                	addi	sp,sp,32
    8000122c:	8082                	ret

000000008000122e <uvmunmap>:
// Remove npages of mappings starting from va. va must be
// page-aligned. It's OK if the mappings don't exist.
// Optionally free the physical memory.
void
uvmunmap(pagetable_t pagetable, uint64 va, uint64 npages, int do_free)
{
    8000122e:	7139                	addi	sp,sp,-64
    80001230:	fc06                	sd	ra,56(sp)
    80001232:	f822                	sd	s0,48(sp)
    80001234:	0080                	addi	s0,sp,64
  uint64 a;
  pte_t *pte;

  if((va % PGSIZE) != 0)
    80001236:	03459793          	slli	a5,a1,0x34
    8000123a:	e38d                	bnez	a5,8000125c <uvmunmap+0x2e>
    8000123c:	f04a                	sd	s2,32(sp)
    8000123e:	ec4e                	sd	s3,24(sp)
    80001240:	e852                	sd	s4,16(sp)
    80001242:	e456                	sd	s5,8(sp)
    80001244:	e05a                	sd	s6,0(sp)
    80001246:	8a2a                	mv	s4,a0
    80001248:	892e                	mv	s2,a1
    8000124a:	8ab6                	mv	s5,a3
    panic("uvmunmap: not aligned");

  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    8000124c:	0632                	slli	a2,a2,0xc
    8000124e:	00b609b3          	add	s3,a2,a1
    80001252:	6b05                	lui	s6,0x1
    80001254:	0535f963          	bgeu	a1,s3,800012a6 <uvmunmap+0x78>
    80001258:	f426                	sd	s1,40(sp)
    8000125a:	a015                	j	8000127e <uvmunmap+0x50>
    8000125c:	f426                	sd	s1,40(sp)
    8000125e:	f04a                	sd	s2,32(sp)
    80001260:	ec4e                	sd	s3,24(sp)
    80001262:	e852                	sd	s4,16(sp)
    80001264:	e456                	sd	s5,8(sp)
    80001266:	e05a                	sd	s6,0(sp)
    panic("uvmunmap: not aligned");
    80001268:	00006517          	auipc	a0,0x6
    8000126c:	eb850513          	addi	a0,a0,-328 # 80007120 <etext+0x120>
    80001270:	db4ff0ef          	jal	80000824 <panic>
      continue;
    if(do_free){
      uint64 pa = PTE2PA(*pte);
      kfree((void*)pa);
    }
    *pte = 0;
    80001274:	0004b023          	sd	zero,0(s1)
  for(a = va; a < va + npages*PGSIZE; a += PGSIZE){
    80001278:	995a                	add	s2,s2,s6
    8000127a:	03397563          	bgeu	s2,s3,800012a4 <uvmunmap+0x76>
    if((pte = walk(pagetable, a, 0)) == 0) // leaf page table entry allocated?
    8000127e:	4601                	li	a2,0
    80001280:	85ca                	mv	a1,s2
    80001282:	8552                	mv	a0,s4
    80001284:	d09ff0ef          	jal	80000f8c <walk>
    80001288:	84aa                	mv	s1,a0
    8000128a:	d57d                	beqz	a0,80001278 <uvmunmap+0x4a>
    if((*pte & PTE_V) == 0)  // has physical page been allocated?
    8000128c:	611c                	ld	a5,0(a0)
    8000128e:	0017f713          	andi	a4,a5,1
    80001292:	d37d                	beqz	a4,80001278 <uvmunmap+0x4a>
    if(do_free){
    80001294:	fe0a80e3          	beqz	s5,80001274 <uvmunmap+0x46>
      uint64 pa = PTE2PA(*pte);
    80001298:	83a9                	srli	a5,a5,0xa
      kfree((void*)pa);
    8000129a:	00c79513          	slli	a0,a5,0xc
    8000129e:	fbeff0ef          	jal	80000a5c <kfree>
    800012a2:	bfc9                	j	80001274 <uvmunmap+0x46>
    800012a4:	74a2                	ld	s1,40(sp)
    800012a6:	7902                	ld	s2,32(sp)
    800012a8:	69e2                	ld	s3,24(sp)
    800012aa:	6a42                	ld	s4,16(sp)
    800012ac:	6aa2                	ld	s5,8(sp)
    800012ae:	6b02                	ld	s6,0(sp)
  }
}
    800012b0:	70e2                	ld	ra,56(sp)
    800012b2:	7442                	ld	s0,48(sp)
    800012b4:	6121                	addi	sp,sp,64
    800012b6:	8082                	ret

00000000800012b8 <uvmdealloc>:
// newsz.  oldsz and newsz need not be page-aligned, nor does newsz
// need to be less than oldsz.  oldsz can be larger than the actual
// process size.  Returns the new process size.
uint64
uvmdealloc(pagetable_t pagetable, uint64 oldsz, uint64 newsz)
{
    800012b8:	1101                	addi	sp,sp,-32
    800012ba:	ec06                	sd	ra,24(sp)
    800012bc:	e822                	sd	s0,16(sp)
    800012be:	e426                	sd	s1,8(sp)
    800012c0:	1000                	addi	s0,sp,32
  if(newsz >= oldsz)
    return oldsz;
    800012c2:	84ae                	mv	s1,a1
  if(newsz >= oldsz)
    800012c4:	00b67d63          	bgeu	a2,a1,800012de <uvmdealloc+0x26>
    800012c8:	84b2                	mv	s1,a2

  if(PGROUNDUP(newsz) < PGROUNDUP(oldsz)){
    800012ca:	6785                	lui	a5,0x1
    800012cc:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800012ce:	00f60733          	add	a4,a2,a5
    800012d2:	76fd                	lui	a3,0xfffff
    800012d4:	8f75                	and	a4,a4,a3
    800012d6:	97ae                	add	a5,a5,a1
    800012d8:	8ff5                	and	a5,a5,a3
    800012da:	00f76863          	bltu	a4,a5,800012ea <uvmdealloc+0x32>
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
  }

  return newsz;
}
    800012de:	8526                	mv	a0,s1
    800012e0:	60e2                	ld	ra,24(sp)
    800012e2:	6442                	ld	s0,16(sp)
    800012e4:	64a2                	ld	s1,8(sp)
    800012e6:	6105                	addi	sp,sp,32
    800012e8:	8082                	ret
    int npages = (PGROUNDUP(oldsz) - PGROUNDUP(newsz)) / PGSIZE;
    800012ea:	8f99                	sub	a5,a5,a4
    800012ec:	83b1                	srli	a5,a5,0xc
    uvmunmap(pagetable, PGROUNDUP(newsz), npages, 1);
    800012ee:	4685                	li	a3,1
    800012f0:	0007861b          	sext.w	a2,a5
    800012f4:	85ba                	mv	a1,a4
    800012f6:	f39ff0ef          	jal	8000122e <uvmunmap>
    800012fa:	b7d5                	j	800012de <uvmdealloc+0x26>

00000000800012fc <uvmalloc>:
  if(newsz < oldsz)
    800012fc:	0ab66163          	bltu	a2,a1,8000139e <uvmalloc+0xa2>
{
    80001300:	715d                	addi	sp,sp,-80
    80001302:	e486                	sd	ra,72(sp)
    80001304:	e0a2                	sd	s0,64(sp)
    80001306:	f84a                	sd	s2,48(sp)
    80001308:	f052                	sd	s4,32(sp)
    8000130a:	ec56                	sd	s5,24(sp)
    8000130c:	e45e                	sd	s7,8(sp)
    8000130e:	0880                	addi	s0,sp,80
    80001310:	8aaa                	mv	s5,a0
    80001312:	8a32                	mv	s4,a2
  oldsz = PGROUNDUP(oldsz);
    80001314:	6785                	lui	a5,0x1
    80001316:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001318:	95be                	add	a1,a1,a5
    8000131a:	77fd                	lui	a5,0xfffff
    8000131c:	00f5f933          	and	s2,a1,a5
    80001320:	8bca                	mv	s7,s2
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001322:	08c97063          	bgeu	s2,a2,800013a2 <uvmalloc+0xa6>
    80001326:	fc26                	sd	s1,56(sp)
    80001328:	f44e                	sd	s3,40(sp)
    8000132a:	e85a                	sd	s6,16(sp)
    memset(mem, 0, PGSIZE);
    8000132c:	6985                	lui	s3,0x1
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    8000132e:	0126eb13          	ori	s6,a3,18
    mem = kalloc();
    80001332:	813ff0ef          	jal	80000b44 <kalloc>
    80001336:	84aa                	mv	s1,a0
    if(mem == 0){
    80001338:	c50d                	beqz	a0,80001362 <uvmalloc+0x66>
    memset(mem, 0, PGSIZE);
    8000133a:	864e                	mv	a2,s3
    8000133c:	4581                	li	a1,0
    8000133e:	9bbff0ef          	jal	80000cf8 <memset>
    if(mappages(pagetable, a, PGSIZE, (uint64)mem, PTE_R|PTE_U|xperm) != 0){
    80001342:	875a                	mv	a4,s6
    80001344:	86a6                	mv	a3,s1
    80001346:	864e                	mv	a2,s3
    80001348:	85ca                	mv	a1,s2
    8000134a:	8556                	mv	a0,s5
    8000134c:	d15ff0ef          	jal	80001060 <mappages>
    80001350:	e915                	bnez	a0,80001384 <uvmalloc+0x88>
  for(a = oldsz; a < newsz; a += PGSIZE){
    80001352:	994e                	add	s2,s2,s3
    80001354:	fd496fe3          	bltu	s2,s4,80001332 <uvmalloc+0x36>
  return newsz;
    80001358:	8552                	mv	a0,s4
    8000135a:	74e2                	ld	s1,56(sp)
    8000135c:	79a2                	ld	s3,40(sp)
    8000135e:	6b42                	ld	s6,16(sp)
    80001360:	a811                	j	80001374 <uvmalloc+0x78>
      uvmdealloc(pagetable, a, oldsz);
    80001362:	865e                	mv	a2,s7
    80001364:	85ca                	mv	a1,s2
    80001366:	8556                	mv	a0,s5
    80001368:	f51ff0ef          	jal	800012b8 <uvmdealloc>
      return 0;
    8000136c:	4501                	li	a0,0
    8000136e:	74e2                	ld	s1,56(sp)
    80001370:	79a2                	ld	s3,40(sp)
    80001372:	6b42                	ld	s6,16(sp)
}
    80001374:	60a6                	ld	ra,72(sp)
    80001376:	6406                	ld	s0,64(sp)
    80001378:	7942                	ld	s2,48(sp)
    8000137a:	7a02                	ld	s4,32(sp)
    8000137c:	6ae2                	ld	s5,24(sp)
    8000137e:	6ba2                	ld	s7,8(sp)
    80001380:	6161                	addi	sp,sp,80
    80001382:	8082                	ret
      kfree(mem);
    80001384:	8526                	mv	a0,s1
    80001386:	ed6ff0ef          	jal	80000a5c <kfree>
      uvmdealloc(pagetable, a, oldsz);
    8000138a:	865e                	mv	a2,s7
    8000138c:	85ca                	mv	a1,s2
    8000138e:	8556                	mv	a0,s5
    80001390:	f29ff0ef          	jal	800012b8 <uvmdealloc>
      return 0;
    80001394:	4501                	li	a0,0
    80001396:	74e2                	ld	s1,56(sp)
    80001398:	79a2                	ld	s3,40(sp)
    8000139a:	6b42                	ld	s6,16(sp)
    8000139c:	bfe1                	j	80001374 <uvmalloc+0x78>
    return oldsz;
    8000139e:	852e                	mv	a0,a1
}
    800013a0:	8082                	ret
  return newsz;
    800013a2:	8532                	mv	a0,a2
    800013a4:	bfc1                	j	80001374 <uvmalloc+0x78>

00000000800013a6 <freewalk>:

// Recursively free page-table pages.
// All leaf mappings must already have been removed.
void
freewalk(pagetable_t pagetable)
{
    800013a6:	7179                	addi	sp,sp,-48
    800013a8:	f406                	sd	ra,40(sp)
    800013aa:	f022                	sd	s0,32(sp)
    800013ac:	ec26                	sd	s1,24(sp)
    800013ae:	e84a                	sd	s2,16(sp)
    800013b0:	e44e                	sd	s3,8(sp)
    800013b2:	1800                	addi	s0,sp,48
    800013b4:	89aa                	mv	s3,a0
  // there are 2^9 = 512 PTEs in a page table.
  for(int i = 0; i < 512; i++){
    800013b6:	84aa                	mv	s1,a0
    800013b8:	6905                	lui	s2,0x1
    800013ba:	992a                	add	s2,s2,a0
    800013bc:	a811                	j	800013d0 <freewalk+0x2a>
      // this PTE points to a lower-level page table.
      uint64 child = PTE2PA(pte);
      freewalk((pagetable_t)child);
      pagetable[i] = 0;
    } else if(pte & PTE_V){
      panic("freewalk: leaf");
    800013be:	00006517          	auipc	a0,0x6
    800013c2:	d7a50513          	addi	a0,a0,-646 # 80007138 <etext+0x138>
    800013c6:	c5eff0ef          	jal	80000824 <panic>
  for(int i = 0; i < 512; i++){
    800013ca:	04a1                	addi	s1,s1,8
    800013cc:	03248163          	beq	s1,s2,800013ee <freewalk+0x48>
    pte_t pte = pagetable[i];
    800013d0:	609c                	ld	a5,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013d2:	0017f713          	andi	a4,a5,1
    800013d6:	db75                	beqz	a4,800013ca <freewalk+0x24>
    800013d8:	00e7f713          	andi	a4,a5,14
    800013dc:	f36d                	bnez	a4,800013be <freewalk+0x18>
      uint64 child = PTE2PA(pte);
    800013de:	83a9                	srli	a5,a5,0xa
      freewalk((pagetable_t)child);
    800013e0:	00c79513          	slli	a0,a5,0xc
    800013e4:	fc3ff0ef          	jal	800013a6 <freewalk>
      pagetable[i] = 0;
    800013e8:	0004b023          	sd	zero,0(s1)
    if((pte & PTE_V) && (pte & (PTE_R|PTE_W|PTE_X)) == 0){
    800013ec:	bff9                	j	800013ca <freewalk+0x24>
    }
  }
  kfree((void*)pagetable);
    800013ee:	854e                	mv	a0,s3
    800013f0:	e6cff0ef          	jal	80000a5c <kfree>
}
    800013f4:	70a2                	ld	ra,40(sp)
    800013f6:	7402                	ld	s0,32(sp)
    800013f8:	64e2                	ld	s1,24(sp)
    800013fa:	6942                	ld	s2,16(sp)
    800013fc:	69a2                	ld	s3,8(sp)
    800013fe:	6145                	addi	sp,sp,48
    80001400:	8082                	ret

0000000080001402 <uvmfree>:

// Free user memory pages,
// then free page-table pages.
void
uvmfree(pagetable_t pagetable, uint64 sz)
{
    80001402:	1101                	addi	sp,sp,-32
    80001404:	ec06                	sd	ra,24(sp)
    80001406:	e822                	sd	s0,16(sp)
    80001408:	e426                	sd	s1,8(sp)
    8000140a:	1000                	addi	s0,sp,32
    8000140c:	84aa                	mv	s1,a0
  if(sz > 0)
    8000140e:	e989                	bnez	a1,80001420 <uvmfree+0x1e>
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
  freewalk(pagetable);
    80001410:	8526                	mv	a0,s1
    80001412:	f95ff0ef          	jal	800013a6 <freewalk>
}
    80001416:	60e2                	ld	ra,24(sp)
    80001418:	6442                	ld	s0,16(sp)
    8000141a:	64a2                	ld	s1,8(sp)
    8000141c:	6105                	addi	sp,sp,32
    8000141e:	8082                	ret
    uvmunmap(pagetable, 0, PGROUNDUP(sz)/PGSIZE, 1);
    80001420:	6785                	lui	a5,0x1
    80001422:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    80001424:	95be                	add	a1,a1,a5
    80001426:	4685                	li	a3,1
    80001428:	00c5d613          	srli	a2,a1,0xc
    8000142c:	4581                	li	a1,0
    8000142e:	e01ff0ef          	jal	8000122e <uvmunmap>
    80001432:	bff9                	j	80001410 <uvmfree+0xe>

0000000080001434 <uvmcopy>:
  pte_t *pte;
  uint64 pa, i;
  uint flags;
  char *mem;

  for(i = 0; i < sz; i += PGSIZE){
    80001434:	ca59                	beqz	a2,800014ca <uvmcopy+0x96>
{
    80001436:	715d                	addi	sp,sp,-80
    80001438:	e486                	sd	ra,72(sp)
    8000143a:	e0a2                	sd	s0,64(sp)
    8000143c:	fc26                	sd	s1,56(sp)
    8000143e:	f84a                	sd	s2,48(sp)
    80001440:	f44e                	sd	s3,40(sp)
    80001442:	f052                	sd	s4,32(sp)
    80001444:	ec56                	sd	s5,24(sp)
    80001446:	e85a                	sd	s6,16(sp)
    80001448:	e45e                	sd	s7,8(sp)
    8000144a:	0880                	addi	s0,sp,80
    8000144c:	8b2a                	mv	s6,a0
    8000144e:	8bae                	mv	s7,a1
    80001450:	8ab2                	mv	s5,a2
  for(i = 0; i < sz; i += PGSIZE){
    80001452:	4481                	li	s1,0
      continue;   // physical page hasn't been allocated
    pa = PTE2PA(*pte);
    flags = PTE_FLAGS(*pte);
    if((mem = kalloc()) == 0)
      goto err;
    memmove(mem, (char*)pa, PGSIZE);
    80001454:	6a05                	lui	s4,0x1
    80001456:	a021                	j	8000145e <uvmcopy+0x2a>
  for(i = 0; i < sz; i += PGSIZE){
    80001458:	94d2                	add	s1,s1,s4
    8000145a:	0554fc63          	bgeu	s1,s5,800014b2 <uvmcopy+0x7e>
    if((pte = walk(old, i, 0)) == 0)
    8000145e:	4601                	li	a2,0
    80001460:	85a6                	mv	a1,s1
    80001462:	855a                	mv	a0,s6
    80001464:	b29ff0ef          	jal	80000f8c <walk>
    80001468:	d965                	beqz	a0,80001458 <uvmcopy+0x24>
    if((*pte & PTE_V) == 0)
    8000146a:	00053983          	ld	s3,0(a0)
    8000146e:	0019f793          	andi	a5,s3,1
    80001472:	d3fd                	beqz	a5,80001458 <uvmcopy+0x24>
    if((mem = kalloc()) == 0)
    80001474:	ed0ff0ef          	jal	80000b44 <kalloc>
    80001478:	892a                	mv	s2,a0
    8000147a:	c11d                	beqz	a0,800014a0 <uvmcopy+0x6c>
    pa = PTE2PA(*pte);
    8000147c:	00a9d593          	srli	a1,s3,0xa
    memmove(mem, (char*)pa, PGSIZE);
    80001480:	8652                	mv	a2,s4
    80001482:	05b2                	slli	a1,a1,0xc
    80001484:	8d5ff0ef          	jal	80000d58 <memmove>
    if(mappages(new, i, PGSIZE, (uint64)mem, flags) != 0){
    80001488:	3ff9f713          	andi	a4,s3,1023
    8000148c:	86ca                	mv	a3,s2
    8000148e:	8652                	mv	a2,s4
    80001490:	85a6                	mv	a1,s1
    80001492:	855e                	mv	a0,s7
    80001494:	bcdff0ef          	jal	80001060 <mappages>
    80001498:	d161                	beqz	a0,80001458 <uvmcopy+0x24>
      kfree(mem);
    8000149a:	854a                	mv	a0,s2
    8000149c:	dc0ff0ef          	jal	80000a5c <kfree>
    }
  }
  return 0;

 err:
  uvmunmap(new, 0, i / PGSIZE, 1);
    800014a0:	4685                	li	a3,1
    800014a2:	00c4d613          	srli	a2,s1,0xc
    800014a6:	4581                	li	a1,0
    800014a8:	855e                	mv	a0,s7
    800014aa:	d85ff0ef          	jal	8000122e <uvmunmap>
  return -1;
    800014ae:	557d                	li	a0,-1
    800014b0:	a011                	j	800014b4 <uvmcopy+0x80>
  return 0;
    800014b2:	4501                	li	a0,0
}
    800014b4:	60a6                	ld	ra,72(sp)
    800014b6:	6406                	ld	s0,64(sp)
    800014b8:	74e2                	ld	s1,56(sp)
    800014ba:	7942                	ld	s2,48(sp)
    800014bc:	79a2                	ld	s3,40(sp)
    800014be:	7a02                	ld	s4,32(sp)
    800014c0:	6ae2                	ld	s5,24(sp)
    800014c2:	6b42                	ld	s6,16(sp)
    800014c4:	6ba2                	ld	s7,8(sp)
    800014c6:	6161                	addi	sp,sp,80
    800014c8:	8082                	ret
  return 0;
    800014ca:	4501                	li	a0,0
}
    800014cc:	8082                	ret

00000000800014ce <uvmclear>:

// mark a PTE invalid for user access.
// used by exec for the user stack guard page.
void
uvmclear(pagetable_t pagetable, uint64 va)
{
    800014ce:	1141                	addi	sp,sp,-16
    800014d0:	e406                	sd	ra,8(sp)
    800014d2:	e022                	sd	s0,0(sp)
    800014d4:	0800                	addi	s0,sp,16
  pte_t *pte;
  
  pte = walk(pagetable, va, 0);
    800014d6:	4601                	li	a2,0
    800014d8:	ab5ff0ef          	jal	80000f8c <walk>
  if(pte == 0)
    800014dc:	c901                	beqz	a0,800014ec <uvmclear+0x1e>
    panic("uvmclear");
  *pte &= ~PTE_U;
    800014de:	611c                	ld	a5,0(a0)
    800014e0:	9bbd                	andi	a5,a5,-17
    800014e2:	e11c                	sd	a5,0(a0)
}
    800014e4:	60a2                	ld	ra,8(sp)
    800014e6:	6402                	ld	s0,0(sp)
    800014e8:	0141                	addi	sp,sp,16
    800014ea:	8082                	ret
    panic("uvmclear");
    800014ec:	00006517          	auipc	a0,0x6
    800014f0:	c5c50513          	addi	a0,a0,-932 # 80007148 <etext+0x148>
    800014f4:	b30ff0ef          	jal	80000824 <panic>

00000000800014f8 <copyinstr>:
copyinstr(pagetable_t pagetable, char *dst, uint64 srcva, uint64 max)
{
  uint64 n, va0, pa0;
  int got_null = 0;

  while(got_null == 0 && max > 0){
    800014f8:	cac5                	beqz	a3,800015a8 <copyinstr+0xb0>
{
    800014fa:	715d                	addi	sp,sp,-80
    800014fc:	e486                	sd	ra,72(sp)
    800014fe:	e0a2                	sd	s0,64(sp)
    80001500:	fc26                	sd	s1,56(sp)
    80001502:	f84a                	sd	s2,48(sp)
    80001504:	f44e                	sd	s3,40(sp)
    80001506:	f052                	sd	s4,32(sp)
    80001508:	ec56                	sd	s5,24(sp)
    8000150a:	e85a                	sd	s6,16(sp)
    8000150c:	e45e                	sd	s7,8(sp)
    8000150e:	0880                	addi	s0,sp,80
    80001510:	8aaa                	mv	s5,a0
    80001512:	84ae                	mv	s1,a1
    80001514:	8bb2                	mv	s7,a2
    80001516:	89b6                	mv	s3,a3
    va0 = PGROUNDDOWN(srcva);
    80001518:	7b7d                	lui	s6,0xfffff
    pa0 = walkaddr(pagetable, va0);
    if(pa0 == 0)
      return -1;
    n = PGSIZE - (srcva - va0);
    8000151a:	6a05                	lui	s4,0x1
    8000151c:	a82d                	j	80001556 <copyinstr+0x5e>
      n = max;

    char *p = (char *) (pa0 + (srcva - va0));
    while(n > 0){
      if(*p == '\0'){
        *dst = '\0';
    8000151e:	00078023          	sb	zero,0(a5)
        got_null = 1;
    80001522:	4785                	li	a5,1
      dst++;
    }

    srcva = va0 + PGSIZE;
  }
  if(got_null){
    80001524:	0017c793          	xori	a5,a5,1
    80001528:	40f0053b          	negw	a0,a5
    return 0;
  } else {
    return -1;
  }
}
    8000152c:	60a6                	ld	ra,72(sp)
    8000152e:	6406                	ld	s0,64(sp)
    80001530:	74e2                	ld	s1,56(sp)
    80001532:	7942                	ld	s2,48(sp)
    80001534:	79a2                	ld	s3,40(sp)
    80001536:	7a02                	ld	s4,32(sp)
    80001538:	6ae2                	ld	s5,24(sp)
    8000153a:	6b42                	ld	s6,16(sp)
    8000153c:	6ba2                	ld	s7,8(sp)
    8000153e:	6161                	addi	sp,sp,80
    80001540:	8082                	ret
    80001542:	fff98713          	addi	a4,s3,-1 # fff <_entry-0x7ffff001>
    80001546:	9726                	add	a4,a4,s1
      --max;
    80001548:	40b709b3          	sub	s3,a4,a1
    srcva = va0 + PGSIZE;
    8000154c:	01490bb3          	add	s7,s2,s4
  while(got_null == 0 && max > 0){
    80001550:	04e58463          	beq	a1,a4,80001598 <copyinstr+0xa0>
{
    80001554:	84be                	mv	s1,a5
    va0 = PGROUNDDOWN(srcva);
    80001556:	016bf933          	and	s2,s7,s6
    pa0 = walkaddr(pagetable, va0);
    8000155a:	85ca                	mv	a1,s2
    8000155c:	8556                	mv	a0,s5
    8000155e:	ac9ff0ef          	jal	80001026 <walkaddr>
    if(pa0 == 0)
    80001562:	cd0d                	beqz	a0,8000159c <copyinstr+0xa4>
    n = PGSIZE - (srcva - va0);
    80001564:	417906b3          	sub	a3,s2,s7
    80001568:	96d2                	add	a3,a3,s4
    if(n > max)
    8000156a:	00d9f363          	bgeu	s3,a3,80001570 <copyinstr+0x78>
    8000156e:	86ce                	mv	a3,s3
    while(n > 0){
    80001570:	ca85                	beqz	a3,800015a0 <copyinstr+0xa8>
    char *p = (char *) (pa0 + (srcva - va0));
    80001572:	01750633          	add	a2,a0,s7
    80001576:	41260633          	sub	a2,a2,s2
    8000157a:	87a6                	mv	a5,s1
      if(*p == '\0'){
    8000157c:	8e05                	sub	a2,a2,s1
    while(n > 0){
    8000157e:	96a6                	add	a3,a3,s1
    80001580:	85be                	mv	a1,a5
      if(*p == '\0'){
    80001582:	00f60733          	add	a4,a2,a5
    80001586:	00074703          	lbu	a4,0(a4)
    8000158a:	db51                	beqz	a4,8000151e <copyinstr+0x26>
        *dst = *p;
    8000158c:	00e78023          	sb	a4,0(a5)
      dst++;
    80001590:	0785                	addi	a5,a5,1
    while(n > 0){
    80001592:	fed797e3          	bne	a5,a3,80001580 <copyinstr+0x88>
    80001596:	b775                	j	80001542 <copyinstr+0x4a>
    80001598:	4781                	li	a5,0
    8000159a:	b769                	j	80001524 <copyinstr+0x2c>
      return -1;
    8000159c:	557d                	li	a0,-1
    8000159e:	b779                	j	8000152c <copyinstr+0x34>
    srcva = va0 + PGSIZE;
    800015a0:	6b85                	lui	s7,0x1
    800015a2:	9bca                	add	s7,s7,s2
    800015a4:	87a6                	mv	a5,s1
    800015a6:	b77d                	j	80001554 <copyinstr+0x5c>
  int got_null = 0;
    800015a8:	4781                	li	a5,0
  if(got_null){
    800015aa:	0017c793          	xori	a5,a5,1
    800015ae:	40f0053b          	negw	a0,a5
}
    800015b2:	8082                	ret

00000000800015b4 <ismapped>:
  return mem;
}

int
ismapped(pagetable_t pagetable, uint64 va)
{
    800015b4:	1141                	addi	sp,sp,-16
    800015b6:	e406                	sd	ra,8(sp)
    800015b8:	e022                	sd	s0,0(sp)
    800015ba:	0800                	addi	s0,sp,16
  pte_t *pte = walk(pagetable, va, 0);
    800015bc:	4601                	li	a2,0
    800015be:	9cfff0ef          	jal	80000f8c <walk>
  if (pte == 0) {
    800015c2:	c119                	beqz	a0,800015c8 <ismapped+0x14>
    return 0;
  }
  if (*pte & PTE_V){
    800015c4:	6108                	ld	a0,0(a0)
    800015c6:	8905                	andi	a0,a0,1
    return 1;
  }
  return 0;
}
    800015c8:	60a2                	ld	ra,8(sp)
    800015ca:	6402                	ld	s0,0(sp)
    800015cc:	0141                	addi	sp,sp,16
    800015ce:	8082                	ret

00000000800015d0 <vmfault>:
{
    800015d0:	711d                	addi	sp,sp,-96
    800015d2:	ec86                	sd	ra,88(sp)
    800015d4:	e8a2                	sd	s0,80(sp)
    800015d6:	e4a6                	sd	s1,72(sp)
    800015d8:	e0ca                	sd	s2,64(sp)
    800015da:	fc4e                	sd	s3,56(sp)
    800015dc:	f456                	sd	s5,40(sp)
    800015de:	1080                	addi	s0,sp,96
    800015e0:	892a                	mv	s2,a0
    800015e2:	84ae                	mv	s1,a1
  struct proc *p = myproc();
    800015e4:	462000ef          	jal	80001a46 <myproc>
    800015e8:	89aa                	mv	s3,a0
  va = PGROUNDDOWN(va);
    800015ea:	77fd                	lui	a5,0xfffff
    800015ec:	8cfd                	and	s1,s1,a5
  if(ismapped(pagetable, va))
    800015ee:	85a6                	mv	a1,s1
    800015f0:	854a                	mv	a0,s2
    800015f2:	fc3ff0ef          	jal	800015b4 <ismapped>
    return 0;
    800015f6:	4a81                	li	s5,0
  if(ismapped(pagetable, va))
    800015f8:	18051963          	bnez	a0,8000178a <vmfault+0x1ba>
  if(p->stackbase && va >= p->stackbase && va < p->stackbase + USERSTACK*PGSIZE){
    800015fc:	3e89b783          	ld	a5,1000(s3)
    80001600:	fff78713          	addi	a4,a5,-1 # ffffffffffffefff <end+0xffffffff7ffd3eb7>
    80001604:	02976263          	bltu	a4,s1,80001628 <vmfault+0x58>
  if (va >= p->sz)
    80001608:	0489b783          	ld	a5,72(s3)
    return 0;
    8000160c:	4a81                	li	s5,0
  if (va >= p->sz)
    8000160e:	16f4fe63          	bgeu	s1,a5,8000178a <vmfault+0x1ba>
  if(p->elf){
    80001612:	1589b783          	ld	a5,344(s3)
    80001616:	14078763          	beqz	a5,80001764 <vmfault+0x194>
    for(int i = 0; i < p->nsegs; i++){
    8000161a:	3e09a683          	lw	a3,992(s3)
    8000161e:	14d05363          	blez	a3,80001764 <vmfault+0x194>
    80001622:	16098793          	addi	a5,s3,352
    80001626:	a075                	j	800016d2 <vmfault+0x102>
  if(p->stackbase && va >= p->stackbase && va < p->stackbase + USERSTACK*PGSIZE){
    80001628:	6705                	lui	a4,0x1
    8000162a:	97ba                	add	a5,a5,a4
    8000162c:	fcf4fee3          	bgeu	s1,a5,80001608 <vmfault+0x38>
    mem = (uint64) kalloc();
    80001630:	d14ff0ef          	jal	80000b44 <kalloc>
    80001634:	892a                	mv	s2,a0
      return 0;
    80001636:	4a81                	li	s5,0
    if(mem == 0)
    80001638:	14050963          	beqz	a0,8000178a <vmfault+0x1ba>
    mem = (uint64) kalloc();
    8000163c:	8aaa                	mv	s5,a0
    memset((void *)mem, 0, PGSIZE);
    8000163e:	6605                	lui	a2,0x1
    80001640:	4581                	li	a1,0
    80001642:	eb6ff0ef          	jal	80000cf8 <memset>
    if(mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0){
    80001646:	4759                	li	a4,22
    80001648:	86ca                	mv	a3,s2
    8000164a:	6605                	lui	a2,0x1
    8000164c:	85a6                	mv	a1,s1
    8000164e:	0509b503          	ld	a0,80(s3)
    80001652:	a0fff0ef          	jal	80001060 <mappages>
    80001656:	12050a63          	beqz	a0,8000178a <vmfault+0x1ba>
      kfree((void*)mem);
    8000165a:	854a                	mv	a0,s2
    8000165c:	c00ff0ef          	jal	80000a5c <kfree>
      return 0;
    80001660:	4a81                	li	s5,0
    80001662:	a225                	j	8000178a <vmfault+0x1ba>
          toread = avail < PGSIZE ? avail : PGSIZE;
    80001664:	893e                	mv	s2,a5
    80001666:	6785                	lui	a5,0x1
    80001668:	0127f363          	bgeu	a5,s2,8000166e <vmfault+0x9e>
    8000166c:	893e                	mv	s2,a5
          ilock(p->elf);
    8000166e:	1589b503          	ld	a0,344(s3)
    80001672:	539010ef          	jal	800033aa <ilock>
          if(readi(p->elf, 0, (uint64)mem, seg_off + page_offset, toread) != (int)toread){
    80001676:	2901                	sext.w	s2,s2
    80001678:	874a                	mv	a4,s2
    8000167a:	019c06bb          	addw	a3,s8,s9
    8000167e:	865e                	mv	a2,s7
    80001680:	4581                	li	a1,0
    80001682:	1589b503          	ld	a0,344(s3)
    80001686:	0b6020ef          	jal	8000373c <readi>
    8000168a:	03250063          	beq	a0,s2,800016aa <vmfault+0xda>
            iunlock(p->elf);
    8000168e:	1589b503          	ld	a0,344(s3)
    80001692:	5c7010ef          	jal	80003458 <iunlock>
            kfree((void*)mem);
    80001696:	855e                	mv	a0,s7
    80001698:	bc4ff0ef          	jal	80000a5c <kfree>
            return 0;
    8000169c:	4a81                	li	s5,0
    8000169e:	7a42                	ld	s4,48(sp)
    800016a0:	7b02                	ld	s6,32(sp)
    800016a2:	6be2                	ld	s7,24(sp)
    800016a4:	6c42                	ld	s8,16(sp)
    800016a6:	6ca2                	ld	s9,8(sp)
    800016a8:	a0cd                	j	8000178a <vmfault+0x1ba>
          iunlock(p->elf);
    800016aa:	1589b503          	ld	a0,344(s3)
    800016ae:	5ab010ef          	jal	80003458 <iunlock>
    800016b2:	a049                	j	80001734 <vmfault+0x164>
          kfree((void*)mem);
    800016b4:	855e                	mv	a0,s7
    800016b6:	ba6ff0ef          	jal	80000a5c <kfree>
          return 0;
    800016ba:	4a81                	li	s5,0
    800016bc:	7a42                	ld	s4,48(sp)
    800016be:	7b02                	ld	s6,32(sp)
    800016c0:	6be2                	ld	s7,24(sp)
    800016c2:	6c42                	ld	s8,16(sp)
    800016c4:	6ca2                	ld	s9,8(sp)
    800016c6:	a0d1                	j	8000178a <vmfault+0x1ba>
    for(int i = 0; i < p->nsegs; i++){
    800016c8:	2505                	addiw	a0,a0,1
    800016ca:	02878793          	addi	a5,a5,40 # 1028 <_entry-0x7fffefd8>
    800016ce:	08a68b63          	beq	a3,a0,80001764 <vmfault+0x194>
      uint64 seg_va = p->segs[i].vaddr;
    800016d2:	0007b903          	ld	s2,0(a5)
      if(va >= seg_va && va < seg_va + seg_memsz){
    800016d6:	ff24e9e3          	bltu	s1,s2,800016c8 <vmfault+0xf8>
    800016da:	6b98                	ld	a4,16(a5)
    800016dc:	974a                	add	a4,a4,s2
    800016de:	fee4f5e3          	bgeu	s1,a4,800016c8 <vmfault+0xf8>
    800016e2:	f852                	sd	s4,48(sp)
    800016e4:	f05a                	sd	s6,32(sp)
    800016e6:	ec5e                	sd	s7,24(sp)
    800016e8:	e862                	sd	s8,16(sp)
      uint64 seg_filesz = p->segs[i].filesz;
    800016ea:	00251793          	slli	a5,a0,0x2
    800016ee:	00a78733          	add	a4,a5,a0
    800016f2:	070e                	slli	a4,a4,0x3
    800016f4:	974e                	add	a4,a4,s3
    800016f6:	16873a03          	ld	s4,360(a4) # 1168 <_entry-0x7fffee98>
      uint64 seg_off = p->segs[i].off;
    800016fa:	17873703          	ld	a4,376(a4)
    800016fe:	8c3a                	mv	s8,a4
      int seg_flags = p->segs[i].flags;
    80001700:	97aa                	add	a5,a5,a0
    80001702:	078e                	slli	a5,a5,0x3
    80001704:	97ce                	add	a5,a5,s3
    80001706:	1807a783          	lw	a5,384(a5)
    8000170a:	8b3e                	mv	s6,a5
        mem = (uint64) kalloc();
    8000170c:	c38ff0ef          	jal	80000b44 <kalloc>
    80001710:	8baa                	mv	s7,a0
          return 0;
    80001712:	4a81                	li	s5,0
        if(mem == 0)
    80001714:	c949                	beqz	a0,800017a6 <vmfault+0x1d6>
    80001716:	e466                	sd	s9,8(sp)
        mem = (uint64) kalloc();
    80001718:	8aaa                	mv	s5,a0
        memset((void*)mem, 0, PGSIZE);
    8000171a:	6605                	lui	a2,0x1
    8000171c:	4581                	li	a1,0
    8000171e:	ddaff0ef          	jal	80000cf8 <memset>
        uint64 page_offset = va - seg_va;
    80001722:	412487b3          	sub	a5,s1,s2
    80001726:	8cbe                	mv	s9,a5
        if(page_offset < seg_filesz){
    80001728:	0147f663          	bgeu	a5,s4,80001734 <vmfault+0x164>
          uint64 avail = seg_filesz - page_offset;
    8000172c:	409a07b3          	sub	a5,s4,s1
    80001730:	97ca                	add	a5,a5,s2
        if(toread > 0){
    80001732:	fb8d                	bnez	a5,80001664 <vmfault+0x94>
        if(seg_flags & ELF_PROG_FLAG_WRITE) perm |= PTE_W;
    80001734:	002b7793          	andi	a5,s6,2
    80001738:	4759                	li	a4,22
    8000173a:	e391                	bnez	a5,8000173e <vmfault+0x16e>
        int perm = PTE_U | PTE_R;
    8000173c:	4749                	li	a4,18
        if(seg_flags & ELF_PROG_FLAG_EXEC) perm |= PTE_X;
    8000173e:	001b7793          	andi	a5,s6,1
    80001742:	0037979b          	slliw	a5,a5,0x3
        if(mappages(p->pagetable, va, PGSIZE, mem, perm) != 0){
    80001746:	8f5d                	or	a4,a4,a5
    80001748:	86de                	mv	a3,s7
    8000174a:	6605                	lui	a2,0x1
    8000174c:	85a6                	mv	a1,s1
    8000174e:	0509b503          	ld	a0,80(s3)
    80001752:	90fff0ef          	jal	80001060 <mappages>
    80001756:	fd39                	bnez	a0,800016b4 <vmfault+0xe4>
    80001758:	7a42                	ld	s4,48(sp)
    8000175a:	7b02                	ld	s6,32(sp)
    8000175c:	6be2                	ld	s7,24(sp)
    8000175e:	6c42                	ld	s8,16(sp)
    80001760:	6ca2                	ld	s9,8(sp)
    80001762:	a025                	j	8000178a <vmfault+0x1ba>
  mem = (uint64) kalloc();
    80001764:	be0ff0ef          	jal	80000b44 <kalloc>
    80001768:	892a                	mv	s2,a0
    return 0;
    8000176a:	4a81                	li	s5,0
  if(mem == 0)
    8000176c:	cd19                	beqz	a0,8000178a <vmfault+0x1ba>
  mem = (uint64) kalloc();
    8000176e:	8aaa                	mv	s5,a0
  memset((void *) mem, 0, PGSIZE);
    80001770:	6605                	lui	a2,0x1
    80001772:	4581                	li	a1,0
    80001774:	d84ff0ef          	jal	80000cf8 <memset>
  if (mappages(p->pagetable, va, PGSIZE, mem, PTE_W|PTE_U|PTE_R) != 0) {
    80001778:	4759                	li	a4,22
    8000177a:	86ca                	mv	a3,s2
    8000177c:	6605                	lui	a2,0x1
    8000177e:	85a6                	mv	a1,s1
    80001780:	0509b503          	ld	a0,80(s3)
    80001784:	8ddff0ef          	jal	80001060 <mappages>
    80001788:	e911                	bnez	a0,8000179c <vmfault+0x1cc>
}
    8000178a:	8556                	mv	a0,s5
    8000178c:	60e6                	ld	ra,88(sp)
    8000178e:	6446                	ld	s0,80(sp)
    80001790:	64a6                	ld	s1,72(sp)
    80001792:	6906                	ld	s2,64(sp)
    80001794:	79e2                	ld	s3,56(sp)
    80001796:	7aa2                	ld	s5,40(sp)
    80001798:	6125                	addi	sp,sp,96
    8000179a:	8082                	ret
    kfree((void *)mem);
    8000179c:	854a                	mv	a0,s2
    8000179e:	abeff0ef          	jal	80000a5c <kfree>
    return 0;
    800017a2:	4a81                	li	s5,0
    800017a4:	b7dd                	j	8000178a <vmfault+0x1ba>
    800017a6:	7a42                	ld	s4,48(sp)
    800017a8:	7b02                	ld	s6,32(sp)
    800017aa:	6be2                	ld	s7,24(sp)
    800017ac:	6c42                	ld	s8,16(sp)
    800017ae:	bff1                	j	8000178a <vmfault+0x1ba>

00000000800017b0 <copyout>:
  while(len > 0){
    800017b0:	cad1                	beqz	a3,80001844 <copyout+0x94>
{
    800017b2:	711d                	addi	sp,sp,-96
    800017b4:	ec86                	sd	ra,88(sp)
    800017b6:	e8a2                	sd	s0,80(sp)
    800017b8:	e4a6                	sd	s1,72(sp)
    800017ba:	e0ca                	sd	s2,64(sp)
    800017bc:	fc4e                	sd	s3,56(sp)
    800017be:	f852                	sd	s4,48(sp)
    800017c0:	f456                	sd	s5,40(sp)
    800017c2:	f05a                	sd	s6,32(sp)
    800017c4:	ec5e                	sd	s7,24(sp)
    800017c6:	e862                	sd	s8,16(sp)
    800017c8:	e466                	sd	s9,8(sp)
    800017ca:	e06a                	sd	s10,0(sp)
    800017cc:	1080                	addi	s0,sp,96
    800017ce:	8baa                	mv	s7,a0
    800017d0:	8a2e                	mv	s4,a1
    800017d2:	8b32                	mv	s6,a2
    800017d4:	8ab6                	mv	s5,a3
    va0 = PGROUNDDOWN(dstva);
    800017d6:	7d7d                	lui	s10,0xfffff
    if(va0 >= MAXVA)
    800017d8:	5cfd                	li	s9,-1
    800017da:	01acdc93          	srli	s9,s9,0x1a
    n = PGSIZE - (dstva - va0);
    800017de:	6c05                	lui	s8,0x1
    800017e0:	a005                	j	80001800 <copyout+0x50>
    memmove((void *)(pa0 + (dstva - va0)), src, n);
    800017e2:	409a0533          	sub	a0,s4,s1
    800017e6:	0009061b          	sext.w	a2,s2
    800017ea:	85da                	mv	a1,s6
    800017ec:	954e                	add	a0,a0,s3
    800017ee:	d6aff0ef          	jal	80000d58 <memmove>
    len -= n;
    800017f2:	412a8ab3          	sub	s5,s5,s2
    src += n;
    800017f6:	9b4a                	add	s6,s6,s2
    dstva = va0 + PGSIZE;
    800017f8:	01848a33          	add	s4,s1,s8
  while(len > 0){
    800017fc:	040a8263          	beqz	s5,80001840 <copyout+0x90>
    va0 = PGROUNDDOWN(dstva);
    80001800:	01aa74b3          	and	s1,s4,s10
    if(va0 >= MAXVA)
    80001804:	049ce263          	bltu	s9,s1,80001848 <copyout+0x98>
    pa0 = walkaddr(pagetable, va0);
    80001808:	85a6                	mv	a1,s1
    8000180a:	855e                	mv	a0,s7
    8000180c:	81bff0ef          	jal	80001026 <walkaddr>
    80001810:	89aa                	mv	s3,a0
    if(pa0 == 0) {
    80001812:	e901                	bnez	a0,80001822 <copyout+0x72>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    80001814:	4601                	li	a2,0
    80001816:	85a6                	mv	a1,s1
    80001818:	855e                	mv	a0,s7
    8000181a:	db7ff0ef          	jal	800015d0 <vmfault>
    8000181e:	89aa                	mv	s3,a0
    80001820:	c139                	beqz	a0,80001866 <copyout+0xb6>
    pte = walk(pagetable, va0, 0);
    80001822:	4601                	li	a2,0
    80001824:	85a6                	mv	a1,s1
    80001826:	855e                	mv	a0,s7
    80001828:	f64ff0ef          	jal	80000f8c <walk>
    if((*pte & PTE_W) == 0)
    8000182c:	611c                	ld	a5,0(a0)
    8000182e:	8b91                	andi	a5,a5,4
    80001830:	cf8d                	beqz	a5,8000186a <copyout+0xba>
    n = PGSIZE - (dstva - va0);
    80001832:	41448933          	sub	s2,s1,s4
    80001836:	9962                	add	s2,s2,s8
    if(n > len)
    80001838:	fb2af5e3          	bgeu	s5,s2,800017e2 <copyout+0x32>
    8000183c:	8956                	mv	s2,s5
    8000183e:	b755                	j	800017e2 <copyout+0x32>
  return 0;
    80001840:	4501                	li	a0,0
    80001842:	a021                	j	8000184a <copyout+0x9a>
    80001844:	4501                	li	a0,0
}
    80001846:	8082                	ret
      return -1;
    80001848:	557d                	li	a0,-1
}
    8000184a:	60e6                	ld	ra,88(sp)
    8000184c:	6446                	ld	s0,80(sp)
    8000184e:	64a6                	ld	s1,72(sp)
    80001850:	6906                	ld	s2,64(sp)
    80001852:	79e2                	ld	s3,56(sp)
    80001854:	7a42                	ld	s4,48(sp)
    80001856:	7aa2                	ld	s5,40(sp)
    80001858:	7b02                	ld	s6,32(sp)
    8000185a:	6be2                	ld	s7,24(sp)
    8000185c:	6c42                	ld	s8,16(sp)
    8000185e:	6ca2                	ld	s9,8(sp)
    80001860:	6d02                	ld	s10,0(sp)
    80001862:	6125                	addi	sp,sp,96
    80001864:	8082                	ret
        return -1;
    80001866:	557d                	li	a0,-1
    80001868:	b7cd                	j	8000184a <copyout+0x9a>
      return -1;
    8000186a:	557d                	li	a0,-1
    8000186c:	bff9                	j	8000184a <copyout+0x9a>

000000008000186e <copyin>:
  while(len > 0){
    8000186e:	c6c9                	beqz	a3,800018f8 <copyin+0x8a>
{
    80001870:	715d                	addi	sp,sp,-80
    80001872:	e486                	sd	ra,72(sp)
    80001874:	e0a2                	sd	s0,64(sp)
    80001876:	fc26                	sd	s1,56(sp)
    80001878:	f84a                	sd	s2,48(sp)
    8000187a:	f44e                	sd	s3,40(sp)
    8000187c:	f052                	sd	s4,32(sp)
    8000187e:	ec56                	sd	s5,24(sp)
    80001880:	e85a                	sd	s6,16(sp)
    80001882:	e45e                	sd	s7,8(sp)
    80001884:	e062                	sd	s8,0(sp)
    80001886:	0880                	addi	s0,sp,80
    80001888:	8baa                	mv	s7,a0
    8000188a:	8aae                	mv	s5,a1
    8000188c:	8932                	mv	s2,a2
    8000188e:	8a36                	mv	s4,a3
    va0 = PGROUNDDOWN(srcva);
    80001890:	7c7d                	lui	s8,0xfffff
    n = PGSIZE - (srcva - va0);
    80001892:	6b05                	lui	s6,0x1
    80001894:	a035                	j	800018c0 <copyin+0x52>
    80001896:	412984b3          	sub	s1,s3,s2
    8000189a:	94da                	add	s1,s1,s6
    if(n > len)
    8000189c:	009a7363          	bgeu	s4,s1,800018a2 <copyin+0x34>
    800018a0:	84d2                	mv	s1,s4
    memmove(dst, (void *)(pa0 + (srcva - va0)), n);
    800018a2:	413905b3          	sub	a1,s2,s3
    800018a6:	0004861b          	sext.w	a2,s1
    800018aa:	95aa                	add	a1,a1,a0
    800018ac:	8556                	mv	a0,s5
    800018ae:	caaff0ef          	jal	80000d58 <memmove>
    len -= n;
    800018b2:	409a0a33          	sub	s4,s4,s1
    dst += n;
    800018b6:	9aa6                	add	s5,s5,s1
    srcva = va0 + PGSIZE;
    800018b8:	01698933          	add	s2,s3,s6
  while(len > 0){
    800018bc:	020a0163          	beqz	s4,800018de <copyin+0x70>
    va0 = PGROUNDDOWN(srcva);
    800018c0:	018979b3          	and	s3,s2,s8
    pa0 = walkaddr(pagetable, va0);
    800018c4:	85ce                	mv	a1,s3
    800018c6:	855e                	mv	a0,s7
    800018c8:	f5eff0ef          	jal	80001026 <walkaddr>
    if(pa0 == 0) {
    800018cc:	f569                	bnez	a0,80001896 <copyin+0x28>
      if((pa0 = vmfault(pagetable, va0, 0)) == 0) {
    800018ce:	4601                	li	a2,0
    800018d0:	85ce                	mv	a1,s3
    800018d2:	855e                	mv	a0,s7
    800018d4:	cfdff0ef          	jal	800015d0 <vmfault>
    800018d8:	fd5d                	bnez	a0,80001896 <copyin+0x28>
        return -1;
    800018da:	557d                	li	a0,-1
    800018dc:	a011                	j	800018e0 <copyin+0x72>
  return 0;
    800018de:	4501                	li	a0,0
}
    800018e0:	60a6                	ld	ra,72(sp)
    800018e2:	6406                	ld	s0,64(sp)
    800018e4:	74e2                	ld	s1,56(sp)
    800018e6:	7942                	ld	s2,48(sp)
    800018e8:	79a2                	ld	s3,40(sp)
    800018ea:	7a02                	ld	s4,32(sp)
    800018ec:	6ae2                	ld	s5,24(sp)
    800018ee:	6b42                	ld	s6,16(sp)
    800018f0:	6ba2                	ld	s7,8(sp)
    800018f2:	6c02                	ld	s8,0(sp)
    800018f4:	6161                	addi	sp,sp,80
    800018f6:	8082                	ret
  return 0;
    800018f8:	4501                	li	a0,0
}
    800018fa:	8082                	ret

00000000800018fc <proc_mapstacks>:
// Allocate a page for each process's kernel stack.
// Map it high in memory, followed by an invalid
// guard page.
void
proc_mapstacks(pagetable_t kpgtbl)
{
    800018fc:	715d                	addi	sp,sp,-80
    800018fe:	e486                	sd	ra,72(sp)
    80001900:	e0a2                	sd	s0,64(sp)
    80001902:	fc26                	sd	s1,56(sp)
    80001904:	f84a                	sd	s2,48(sp)
    80001906:	f44e                	sd	s3,40(sp)
    80001908:	f052                	sd	s4,32(sp)
    8000190a:	ec56                	sd	s5,24(sp)
    8000190c:	e85a                	sd	s6,16(sp)
    8000190e:	e45e                	sd	s7,8(sp)
    80001910:	0880                	addi	s0,sp,80
    80001912:	89aa                	mv	s3,a0
  struct proc *p;
  
  for(p = proc; p < &proc[NPROC]; p++) {
    80001914:	0000e497          	auipc	s1,0xe
    80001918:	45448493          	addi	s1,s1,1108 # 8000fd68 <proc>
    char *pa = kalloc();
    if(pa == 0)
      panic("kalloc");
    uint64 va = KSTACK((int) (p - proc));
    8000191c:	8ba6                	mv	s7,s1
    8000191e:	04000937          	lui	s2,0x4000
    80001922:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    80001924:	0932                	slli	s2,s2,0xc
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001926:	4b19                	li	s6,6
    80001928:	6a85                	lui	s5,0x1
  for(p = proc; p < &proc[NPROC]; p++) {
    8000192a:	0001ea17          	auipc	s4,0x1e
    8000192e:	43ea0a13          	addi	s4,s4,1086 # 8001fd68 <tickslock>
    char *pa = kalloc();
    80001932:	a12ff0ef          	jal	80000b44 <kalloc>
    80001936:	862a                	mv	a2,a0
    if(pa == 0)
    80001938:	cd0d                	beqz	a0,80001972 <proc_mapstacks+0x76>
    uint64 va = KSTACK((int) (p - proc));
    8000193a:	417485b3          	sub	a1,s1,s7
    8000193e:	85a9                	srai	a1,a1,0xa
    80001940:	05b6                	slli	a1,a1,0xd
    80001942:	6789                	lui	a5,0x2
    80001944:	9dbd                	addw	a1,a1,a5
    kvmmap(kpgtbl, va, (uint64)pa, PGSIZE, PTE_R | PTE_W);
    80001946:	875a                	mv	a4,s6
    80001948:	86d6                	mv	a3,s5
    8000194a:	40b905b3          	sub	a1,s2,a1
    8000194e:	854e                	mv	a0,s3
    80001950:	fc6ff0ef          	jal	80001116 <kvmmap>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001954:	40048493          	addi	s1,s1,1024
    80001958:	fd449de3          	bne	s1,s4,80001932 <proc_mapstacks+0x36>
  }
}
    8000195c:	60a6                	ld	ra,72(sp)
    8000195e:	6406                	ld	s0,64(sp)
    80001960:	74e2                	ld	s1,56(sp)
    80001962:	7942                	ld	s2,48(sp)
    80001964:	79a2                	ld	s3,40(sp)
    80001966:	7a02                	ld	s4,32(sp)
    80001968:	6ae2                	ld	s5,24(sp)
    8000196a:	6b42                	ld	s6,16(sp)
    8000196c:	6ba2                	ld	s7,8(sp)
    8000196e:	6161                	addi	sp,sp,80
    80001970:	8082                	ret
      panic("kalloc");
    80001972:	00005517          	auipc	a0,0x5
    80001976:	7e650513          	addi	a0,a0,2022 # 80007158 <etext+0x158>
    8000197a:	eabfe0ef          	jal	80000824 <panic>

000000008000197e <procinit>:

// initialize the proc table.
void
procinit(void)
{
    8000197e:	7139                	addi	sp,sp,-64
    80001980:	fc06                	sd	ra,56(sp)
    80001982:	f822                	sd	s0,48(sp)
    80001984:	f426                	sd	s1,40(sp)
    80001986:	f04a                	sd	s2,32(sp)
    80001988:	ec4e                	sd	s3,24(sp)
    8000198a:	e852                	sd	s4,16(sp)
    8000198c:	e456                	sd	s5,8(sp)
    8000198e:	0080                	addi	s0,sp,64
  struct proc *p;
  
  initlock(&pid_lock, "nextpid");
    80001990:	00005597          	auipc	a1,0x5
    80001994:	7d058593          	addi	a1,a1,2000 # 80007160 <etext+0x160>
    80001998:	0000e517          	auipc	a0,0xe
    8000199c:	fa050513          	addi	a0,a0,-96 # 8000f938 <pid_lock>
    800019a0:	9feff0ef          	jal	80000b9e <initlock>
  initlock(&wait_lock, "wait_lock");
    800019a4:	00005597          	auipc	a1,0x5
    800019a8:	7c458593          	addi	a1,a1,1988 # 80007168 <etext+0x168>
    800019ac:	0000e517          	auipc	a0,0xe
    800019b0:	fa450513          	addi	a0,a0,-92 # 8000f950 <wait_lock>
    800019b4:	9eaff0ef          	jal	80000b9e <initlock>
  for(p = proc; p < &proc[NPROC]; p++) {
    800019b8:	0000e497          	auipc	s1,0xe
    800019bc:	3b048493          	addi	s1,s1,944 # 8000fd68 <proc>
      initlock(&p->lock, "proc");
    800019c0:	00005a97          	auipc	s5,0x5
    800019c4:	7b8a8a93          	addi	s5,s5,1976 # 80007178 <etext+0x178>
      p->state = UNUSED;
      p->kstack = KSTACK((int) (p - proc));
    800019c8:	8a26                	mv	s4,s1
    800019ca:	04000937          	lui	s2,0x4000
    800019ce:	197d                	addi	s2,s2,-1 # 3ffffff <_entry-0x7c000001>
    800019d0:	0932                	slli	s2,s2,0xc
  for(p = proc; p < &proc[NPROC]; p++) {
    800019d2:	0001e997          	auipc	s3,0x1e
    800019d6:	39698993          	addi	s3,s3,918 # 8001fd68 <tickslock>
      initlock(&p->lock, "proc");
    800019da:	85d6                	mv	a1,s5
    800019dc:	8526                	mv	a0,s1
    800019de:	9c0ff0ef          	jal	80000b9e <initlock>
      p->state = UNUSED;
    800019e2:	0004ac23          	sw	zero,24(s1)
      p->kstack = KSTACK((int) (p - proc));
    800019e6:	414487b3          	sub	a5,s1,s4
    800019ea:	87a9                	srai	a5,a5,0xa
    800019ec:	07b6                	slli	a5,a5,0xd
    800019ee:	6709                	lui	a4,0x2
    800019f0:	9fb9                	addw	a5,a5,a4
    800019f2:	40f907b3          	sub	a5,s2,a5
    800019f6:	e0bc                	sd	a5,64(s1)
  for(p = proc; p < &proc[NPROC]; p++) {
    800019f8:	40048493          	addi	s1,s1,1024
    800019fc:	fd349fe3          	bne	s1,s3,800019da <procinit+0x5c>
  }
}
    80001a00:	70e2                	ld	ra,56(sp)
    80001a02:	7442                	ld	s0,48(sp)
    80001a04:	74a2                	ld	s1,40(sp)
    80001a06:	7902                	ld	s2,32(sp)
    80001a08:	69e2                	ld	s3,24(sp)
    80001a0a:	6a42                	ld	s4,16(sp)
    80001a0c:	6aa2                	ld	s5,8(sp)
    80001a0e:	6121                	addi	sp,sp,64
    80001a10:	8082                	ret

0000000080001a12 <cpuid>:
// Must be called with interrupts disabled,
// to prevent race with process being moved
// to a different CPU.
int
cpuid()
{
    80001a12:	1141                	addi	sp,sp,-16
    80001a14:	e406                	sd	ra,8(sp)
    80001a16:	e022                	sd	s0,0(sp)
    80001a18:	0800                	addi	s0,sp,16
  asm volatile("mv %0, tp" : "=r" (x) );
    80001a1a:	8512                	mv	a0,tp
  int id = r_tp();
  return id;
}
    80001a1c:	2501                	sext.w	a0,a0
    80001a1e:	60a2                	ld	ra,8(sp)
    80001a20:	6402                	ld	s0,0(sp)
    80001a22:	0141                	addi	sp,sp,16
    80001a24:	8082                	ret

0000000080001a26 <mycpu>:

// Return this CPU's cpu struct.
// Interrupts must be disabled.
struct cpu*
mycpu(void)
{
    80001a26:	1141                	addi	sp,sp,-16
    80001a28:	e406                	sd	ra,8(sp)
    80001a2a:	e022                	sd	s0,0(sp)
    80001a2c:	0800                	addi	s0,sp,16
    80001a2e:	8792                	mv	a5,tp
  int id = cpuid();
  struct cpu *c = &cpus[id];
    80001a30:	2781                	sext.w	a5,a5
    80001a32:	079e                	slli	a5,a5,0x7
  return c;
}
    80001a34:	0000e517          	auipc	a0,0xe
    80001a38:	f3450513          	addi	a0,a0,-204 # 8000f968 <cpus>
    80001a3c:	953e                	add	a0,a0,a5
    80001a3e:	60a2                	ld	ra,8(sp)
    80001a40:	6402                	ld	s0,0(sp)
    80001a42:	0141                	addi	sp,sp,16
    80001a44:	8082                	ret

0000000080001a46 <myproc>:

// Return the current struct proc *, or zero if none.
struct proc*
myproc(void)
{
    80001a46:	1101                	addi	sp,sp,-32
    80001a48:	ec06                	sd	ra,24(sp)
    80001a4a:	e822                	sd	s0,16(sp)
    80001a4c:	e426                	sd	s1,8(sp)
    80001a4e:	1000                	addi	s0,sp,32
  push_off();
    80001a50:	994ff0ef          	jal	80000be4 <push_off>
    80001a54:	8792                	mv	a5,tp
  struct cpu *c = mycpu();
  struct proc *p = c->proc;
    80001a56:	2781                	sext.w	a5,a5
    80001a58:	079e                	slli	a5,a5,0x7
    80001a5a:	0000e717          	auipc	a4,0xe
    80001a5e:	ede70713          	addi	a4,a4,-290 # 8000f938 <pid_lock>
    80001a62:	97ba                	add	a5,a5,a4
    80001a64:	7b9c                	ld	a5,48(a5)
    80001a66:	84be                	mv	s1,a5
  pop_off();
    80001a68:	a04ff0ef          	jal	80000c6c <pop_off>
  return p;
}
    80001a6c:	8526                	mv	a0,s1
    80001a6e:	60e2                	ld	ra,24(sp)
    80001a70:	6442                	ld	s0,16(sp)
    80001a72:	64a2                	ld	s1,8(sp)
    80001a74:	6105                	addi	sp,sp,32
    80001a76:	8082                	ret

0000000080001a78 <forkret>:

// A fork child's very first scheduling by scheduler()
// will swtch to forkret.
void
forkret(void)
{
    80001a78:	7179                	addi	sp,sp,-48
    80001a7a:	f406                	sd	ra,40(sp)
    80001a7c:	f022                	sd	s0,32(sp)
    80001a7e:	ec26                	sd	s1,24(sp)
    80001a80:	1800                	addi	s0,sp,48
  extern char userret[];
  static int first = 1;
  struct proc *p = myproc();
    80001a82:	fc5ff0ef          	jal	80001a46 <myproc>
    80001a86:	84aa                	mv	s1,a0

  // Still holding p->lock from scheduler.
  release(&p->lock);
    80001a88:	a34ff0ef          	jal	80000cbc <release>

  if (first) {
    80001a8c:	00006797          	auipc	a5,0x6
    80001a90:	d747a783          	lw	a5,-652(a5) # 80007800 <first.1>
    80001a94:	cf95                	beqz	a5,80001ad0 <forkret+0x58>
    // File system initialization must be run in the context of a
    // regular process (e.g., because it calls sleep), and thus cannot
    // be run from main().
    fsinit(ROOTDEV);
    80001a96:	4505                	li	a0,1
    80001a98:	407010ef          	jal	8000369e <fsinit>

    first = 0;
    80001a9c:	00006797          	auipc	a5,0x6
    80001aa0:	d607a223          	sw	zero,-668(a5) # 80007800 <first.1>
    // ensure other cores see first=0.
    __sync_synchronize();
    80001aa4:	0330000f          	fence	rw,rw

    // We can invoke kexec() now that file system is initialized.
    // Put the return value (argc) of kexec into a0.
    p->trapframe->a0 = kexec("/init", (char *[]){ "/init", 0 });
    80001aa8:	00005797          	auipc	a5,0x5
    80001aac:	6d878793          	addi	a5,a5,1752 # 80007180 <etext+0x180>
    80001ab0:	fcf43823          	sd	a5,-48(s0)
    80001ab4:	fc043c23          	sd	zero,-40(s0)
    80001ab8:	fd040593          	addi	a1,s0,-48
    80001abc:	853e                	mv	a0,a5
    80001abe:	569020ef          	jal	80004826 <kexec>
    80001ac2:	6cbc                	ld	a5,88(s1)
    80001ac4:	fba8                	sd	a0,112(a5)
    if (p->trapframe->a0 == -1) {
    80001ac6:	6cbc                	ld	a5,88(s1)
    80001ac8:	7bb8                	ld	a4,112(a5)
    80001aca:	57fd                	li	a5,-1
    80001acc:	02f70d63          	beq	a4,a5,80001b06 <forkret+0x8e>
      panic("exec");
    }
  }

  // return to user space, mimicing usertrap()'s return.
  prepare_return();
    80001ad0:	337000ef          	jal	80002606 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80001ad4:	68a8                	ld	a0,80(s1)
    80001ad6:	8131                	srli	a0,a0,0xc
  uint64 trampoline_userret = TRAMPOLINE + (userret - trampoline);
    80001ad8:	04000737          	lui	a4,0x4000
    80001adc:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80001ade:	0732                	slli	a4,a4,0xc
    80001ae0:	00004797          	auipc	a5,0x4
    80001ae4:	5bc78793          	addi	a5,a5,1468 # 8000609c <userret>
    80001ae8:	00004697          	auipc	a3,0x4
    80001aec:	51868693          	addi	a3,a3,1304 # 80006000 <_trampoline>
    80001af0:	8f95                	sub	a5,a5,a3
    80001af2:	97ba                	add	a5,a5,a4
  ((void (*)(uint64))trampoline_userret)(satp);
    80001af4:	577d                	li	a4,-1
    80001af6:	177e                	slli	a4,a4,0x3f
    80001af8:	8d59                	or	a0,a0,a4
    80001afa:	9782                	jalr	a5
}
    80001afc:	70a2                	ld	ra,40(sp)
    80001afe:	7402                	ld	s0,32(sp)
    80001b00:	64e2                	ld	s1,24(sp)
    80001b02:	6145                	addi	sp,sp,48
    80001b04:	8082                	ret
      panic("exec");
    80001b06:	00005517          	auipc	a0,0x5
    80001b0a:	68250513          	addi	a0,a0,1666 # 80007188 <etext+0x188>
    80001b0e:	d17fe0ef          	jal	80000824 <panic>

0000000080001b12 <allocpid>:
{
    80001b12:	1101                	addi	sp,sp,-32
    80001b14:	ec06                	sd	ra,24(sp)
    80001b16:	e822                	sd	s0,16(sp)
    80001b18:	e426                	sd	s1,8(sp)
    80001b1a:	1000                	addi	s0,sp,32
  acquire(&pid_lock);
    80001b1c:	0000e517          	auipc	a0,0xe
    80001b20:	e1c50513          	addi	a0,a0,-484 # 8000f938 <pid_lock>
    80001b24:	904ff0ef          	jal	80000c28 <acquire>
  pid = nextpid;
    80001b28:	00006797          	auipc	a5,0x6
    80001b2c:	cdc78793          	addi	a5,a5,-804 # 80007804 <nextpid>
    80001b30:	4384                	lw	s1,0(a5)
  nextpid = nextpid + 1;
    80001b32:	0014871b          	addiw	a4,s1,1
    80001b36:	c398                	sw	a4,0(a5)
  release(&pid_lock);
    80001b38:	0000e517          	auipc	a0,0xe
    80001b3c:	e0050513          	addi	a0,a0,-512 # 8000f938 <pid_lock>
    80001b40:	97cff0ef          	jal	80000cbc <release>
}
    80001b44:	8526                	mv	a0,s1
    80001b46:	60e2                	ld	ra,24(sp)
    80001b48:	6442                	ld	s0,16(sp)
    80001b4a:	64a2                	ld	s1,8(sp)
    80001b4c:	6105                	addi	sp,sp,32
    80001b4e:	8082                	ret

0000000080001b50 <proc_pagetable>:
{
    80001b50:	1101                	addi	sp,sp,-32
    80001b52:	ec06                	sd	ra,24(sp)
    80001b54:	e822                	sd	s0,16(sp)
    80001b56:	e426                	sd	s1,8(sp)
    80001b58:	e04a                	sd	s2,0(sp)
    80001b5a:	1000                	addi	s0,sp,32
    80001b5c:	892a                	mv	s2,a0
  pagetable = uvmcreate();
    80001b5e:	eaaff0ef          	jal	80001208 <uvmcreate>
    80001b62:	84aa                	mv	s1,a0
  if(pagetable == 0)
    80001b64:	cd05                	beqz	a0,80001b9c <proc_pagetable+0x4c>
  if(mappages(pagetable, TRAMPOLINE, PGSIZE,
    80001b66:	4729                	li	a4,10
    80001b68:	00004697          	auipc	a3,0x4
    80001b6c:	49868693          	addi	a3,a3,1176 # 80006000 <_trampoline>
    80001b70:	6605                	lui	a2,0x1
    80001b72:	040005b7          	lui	a1,0x4000
    80001b76:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001b78:	05b2                	slli	a1,a1,0xc
    80001b7a:	ce6ff0ef          	jal	80001060 <mappages>
    80001b7e:	02054663          	bltz	a0,80001baa <proc_pagetable+0x5a>
  if(mappages(pagetable, TRAPFRAME, PGSIZE,
    80001b82:	4719                	li	a4,6
    80001b84:	05893683          	ld	a3,88(s2)
    80001b88:	6605                	lui	a2,0x1
    80001b8a:	020005b7          	lui	a1,0x2000
    80001b8e:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001b90:	05b6                	slli	a1,a1,0xd
    80001b92:	8526                	mv	a0,s1
    80001b94:	cccff0ef          	jal	80001060 <mappages>
    80001b98:	00054f63          	bltz	a0,80001bb6 <proc_pagetable+0x66>
}
    80001b9c:	8526                	mv	a0,s1
    80001b9e:	60e2                	ld	ra,24(sp)
    80001ba0:	6442                	ld	s0,16(sp)
    80001ba2:	64a2                	ld	s1,8(sp)
    80001ba4:	6902                	ld	s2,0(sp)
    80001ba6:	6105                	addi	sp,sp,32
    80001ba8:	8082                	ret
    uvmfree(pagetable, 0);
    80001baa:	4581                	li	a1,0
    80001bac:	8526                	mv	a0,s1
    80001bae:	855ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001bb2:	4481                	li	s1,0
    80001bb4:	b7e5                	j	80001b9c <proc_pagetable+0x4c>
    uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001bb6:	4681                	li	a3,0
    80001bb8:	4605                	li	a2,1
    80001bba:	040005b7          	lui	a1,0x4000
    80001bbe:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bc0:	05b2                	slli	a1,a1,0xc
    80001bc2:	8526                	mv	a0,s1
    80001bc4:	e6aff0ef          	jal	8000122e <uvmunmap>
    uvmfree(pagetable, 0);
    80001bc8:	4581                	li	a1,0
    80001bca:	8526                	mv	a0,s1
    80001bcc:	837ff0ef          	jal	80001402 <uvmfree>
    return 0;
    80001bd0:	4481                	li	s1,0
    80001bd2:	b7e9                	j	80001b9c <proc_pagetable+0x4c>

0000000080001bd4 <proc_freepagetable>:
{
    80001bd4:	1101                	addi	sp,sp,-32
    80001bd6:	ec06                	sd	ra,24(sp)
    80001bd8:	e822                	sd	s0,16(sp)
    80001bda:	e426                	sd	s1,8(sp)
    80001bdc:	e04a                	sd	s2,0(sp)
    80001bde:	1000                	addi	s0,sp,32
    80001be0:	84aa                	mv	s1,a0
    80001be2:	892e                	mv	s2,a1
  uvmunmap(pagetable, TRAMPOLINE, 1, 0);
    80001be4:	4681                	li	a3,0
    80001be6:	4605                	li	a2,1
    80001be8:	040005b7          	lui	a1,0x4000
    80001bec:	15fd                	addi	a1,a1,-1 # 3ffffff <_entry-0x7c000001>
    80001bee:	05b2                	slli	a1,a1,0xc
    80001bf0:	e3eff0ef          	jal	8000122e <uvmunmap>
  uvmunmap(pagetable, TRAPFRAME, 1, 0);
    80001bf4:	4681                	li	a3,0
    80001bf6:	4605                	li	a2,1
    80001bf8:	020005b7          	lui	a1,0x2000
    80001bfc:	15fd                	addi	a1,a1,-1 # 1ffffff <_entry-0x7e000001>
    80001bfe:	05b6                	slli	a1,a1,0xd
    80001c00:	8526                	mv	a0,s1
    80001c02:	e2cff0ef          	jal	8000122e <uvmunmap>
  uvmfree(pagetable, sz);
    80001c06:	85ca                	mv	a1,s2
    80001c08:	8526                	mv	a0,s1
    80001c0a:	ff8ff0ef          	jal	80001402 <uvmfree>
}
    80001c0e:	60e2                	ld	ra,24(sp)
    80001c10:	6442                	ld	s0,16(sp)
    80001c12:	64a2                	ld	s1,8(sp)
    80001c14:	6902                	ld	s2,0(sp)
    80001c16:	6105                	addi	sp,sp,32
    80001c18:	8082                	ret

0000000080001c1a <freeproc>:
{
    80001c1a:	1101                	addi	sp,sp,-32
    80001c1c:	ec06                	sd	ra,24(sp)
    80001c1e:	e822                	sd	s0,16(sp)
    80001c20:	e426                	sd	s1,8(sp)
    80001c22:	1000                	addi	s0,sp,32
    80001c24:	84aa                	mv	s1,a0
  if(p->trapframe)
    80001c26:	6d28                	ld	a0,88(a0)
    80001c28:	c119                	beqz	a0,80001c2e <freeproc+0x14>
    kfree((void*)p->trapframe);
    80001c2a:	e33fe0ef          	jal	80000a5c <kfree>
  p->trapframe = 0;
    80001c2e:	0404bc23          	sd	zero,88(s1)
  if(p->pagetable)
    80001c32:	68a8                	ld	a0,80(s1)
    80001c34:	c501                	beqz	a0,80001c3c <freeproc+0x22>
    proc_freepagetable(p->pagetable, p->sz);
    80001c36:	64ac                	ld	a1,72(s1)
    80001c38:	f9dff0ef          	jal	80001bd4 <proc_freepagetable>
  p->pagetable = 0;
    80001c3c:	0404b823          	sd	zero,80(s1)
  p->sz = 0;
    80001c40:	0404b423          	sd	zero,72(s1)
  if(p->elf){
    80001c44:	1584b503          	ld	a0,344(s1)
    80001c48:	c509                	beqz	a0,80001c52 <freeproc+0x38>
    iput(p->elf);
    80001c4a:	0e3010ef          	jal	8000352c <iput>
    p->elf = 0;
    80001c4e:	1404bc23          	sd	zero,344(s1)
  p->pid = 0;
    80001c52:	0204a823          	sw	zero,48(s1)
  p->parent = 0;
    80001c56:	0204bc23          	sd	zero,56(s1)
  p->name[0] = 0;
    80001c5a:	3e048823          	sb	zero,1008(s1)
  p->chan = 0;
    80001c5e:	0204b023          	sd	zero,32(s1)
  p->killed = 0;
    80001c62:	0204a423          	sw	zero,40(s1)
  p->xstate = 0;
    80001c66:	0204a623          	sw	zero,44(s1)
  p->state = UNUSED;
    80001c6a:	0004ac23          	sw	zero,24(s1)
}
    80001c6e:	60e2                	ld	ra,24(sp)
    80001c70:	6442                	ld	s0,16(sp)
    80001c72:	64a2                	ld	s1,8(sp)
    80001c74:	6105                	addi	sp,sp,32
    80001c76:	8082                	ret

0000000080001c78 <allocproc>:
{
    80001c78:	1101                	addi	sp,sp,-32
    80001c7a:	ec06                	sd	ra,24(sp)
    80001c7c:	e822                	sd	s0,16(sp)
    80001c7e:	e426                	sd	s1,8(sp)
    80001c80:	e04a                	sd	s2,0(sp)
    80001c82:	1000                	addi	s0,sp,32
  for(p = proc; p < &proc[NPROC]; p++) {
    80001c84:	0000e497          	auipc	s1,0xe
    80001c88:	0e448493          	addi	s1,s1,228 # 8000fd68 <proc>
    80001c8c:	0001e917          	auipc	s2,0x1e
    80001c90:	0dc90913          	addi	s2,s2,220 # 8001fd68 <tickslock>
    acquire(&p->lock);
    80001c94:	8526                	mv	a0,s1
    80001c96:	f93fe0ef          	jal	80000c28 <acquire>
    if(p->state == UNUSED) {
    80001c9a:	4c9c                	lw	a5,24(s1)
    80001c9c:	cb91                	beqz	a5,80001cb0 <allocproc+0x38>
      release(&p->lock);
    80001c9e:	8526                	mv	a0,s1
    80001ca0:	81cff0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80001ca4:	40048493          	addi	s1,s1,1024
    80001ca8:	ff2496e3          	bne	s1,s2,80001c94 <allocproc+0x1c>
  return 0;
    80001cac:	4481                	li	s1,0
    80001cae:	a0b9                	j	80001cfc <allocproc+0x84>
  p->pid = allocpid();
    80001cb0:	e63ff0ef          	jal	80001b12 <allocpid>
    80001cb4:	d888                	sw	a0,48(s1)
  p->state = USED;
    80001cb6:	4785                	li	a5,1
    80001cb8:	cc9c                	sw	a5,24(s1)
  p->elf = 0;
    80001cba:	1404bc23          	sd	zero,344(s1)
  p->nsegs = 0;
    80001cbe:	3e04a023          	sw	zero,992(s1)
  p->stackbase = 0;
    80001cc2:	3e04b423          	sd	zero,1000(s1)
  if((p->trapframe = (struct trapframe *)kalloc()) == 0){
    80001cc6:	e7ffe0ef          	jal	80000b44 <kalloc>
    80001cca:	892a                	mv	s2,a0
    80001ccc:	eca8                	sd	a0,88(s1)
    80001cce:	cd15                	beqz	a0,80001d0a <allocproc+0x92>
  p->pagetable = proc_pagetable(p);
    80001cd0:	8526                	mv	a0,s1
    80001cd2:	e7fff0ef          	jal	80001b50 <proc_pagetable>
    80001cd6:	892a                	mv	s2,a0
    80001cd8:	e8a8                	sd	a0,80(s1)
  if(p->pagetable == 0){
    80001cda:	c121                	beqz	a0,80001d1a <allocproc+0xa2>
  memset(&p->context, 0, sizeof(p->context));
    80001cdc:	07000613          	li	a2,112
    80001ce0:	4581                	li	a1,0
    80001ce2:	06048513          	addi	a0,s1,96
    80001ce6:	812ff0ef          	jal	80000cf8 <memset>
  p->context.ra = (uint64)forkret;
    80001cea:	00000797          	auipc	a5,0x0
    80001cee:	d8e78793          	addi	a5,a5,-626 # 80001a78 <forkret>
    80001cf2:	f0bc                	sd	a5,96(s1)
  p->context.sp = p->kstack + PGSIZE;
    80001cf4:	60bc                	ld	a5,64(s1)
    80001cf6:	6705                	lui	a4,0x1
    80001cf8:	97ba                	add	a5,a5,a4
    80001cfa:	f4bc                	sd	a5,104(s1)
}
    80001cfc:	8526                	mv	a0,s1
    80001cfe:	60e2                	ld	ra,24(sp)
    80001d00:	6442                	ld	s0,16(sp)
    80001d02:	64a2                	ld	s1,8(sp)
    80001d04:	6902                	ld	s2,0(sp)
    80001d06:	6105                	addi	sp,sp,32
    80001d08:	8082                	ret
    freeproc(p);
    80001d0a:	8526                	mv	a0,s1
    80001d0c:	f0fff0ef          	jal	80001c1a <freeproc>
    release(&p->lock);
    80001d10:	8526                	mv	a0,s1
    80001d12:	fabfe0ef          	jal	80000cbc <release>
    return 0;
    80001d16:	84ca                	mv	s1,s2
    80001d18:	b7d5                	j	80001cfc <allocproc+0x84>
    freeproc(p);
    80001d1a:	8526                	mv	a0,s1
    80001d1c:	effff0ef          	jal	80001c1a <freeproc>
    release(&p->lock);
    80001d20:	8526                	mv	a0,s1
    80001d22:	f9bfe0ef          	jal	80000cbc <release>
    return 0;
    80001d26:	84ca                	mv	s1,s2
    80001d28:	bfd1                	j	80001cfc <allocproc+0x84>

0000000080001d2a <userinit>:
{
    80001d2a:	1101                	addi	sp,sp,-32
    80001d2c:	ec06                	sd	ra,24(sp)
    80001d2e:	e822                	sd	s0,16(sp)
    80001d30:	e426                	sd	s1,8(sp)
    80001d32:	1000                	addi	s0,sp,32
  p = allocproc();
    80001d34:	f45ff0ef          	jal	80001c78 <allocproc>
    80001d38:	84aa                	mv	s1,a0
  initproc = p;
    80001d3a:	00006797          	auipc	a5,0x6
    80001d3e:	aea7bb23          	sd	a0,-1290(a5) # 80007830 <initproc>
  p->cwd = namei("/");
    80001d42:	00005517          	auipc	a0,0x5
    80001d46:	44e50513          	addi	a0,a0,1102 # 80007190 <etext+0x190>
    80001d4a:	68f010ef          	jal	80003bd8 <namei>
    80001d4e:	14a4b823          	sd	a0,336(s1)
  p->state = RUNNABLE;
    80001d52:	478d                	li	a5,3
    80001d54:	cc9c                	sw	a5,24(s1)
  release(&p->lock);
    80001d56:	8526                	mv	a0,s1
    80001d58:	f65fe0ef          	jal	80000cbc <release>
}
    80001d5c:	60e2                	ld	ra,24(sp)
    80001d5e:	6442                	ld	s0,16(sp)
    80001d60:	64a2                	ld	s1,8(sp)
    80001d62:	6105                	addi	sp,sp,32
    80001d64:	8082                	ret

0000000080001d66 <growproc>:
{
    80001d66:	1101                	addi	sp,sp,-32
    80001d68:	ec06                	sd	ra,24(sp)
    80001d6a:	e822                	sd	s0,16(sp)
    80001d6c:	e426                	sd	s1,8(sp)
    80001d6e:	e04a                	sd	s2,0(sp)
    80001d70:	1000                	addi	s0,sp,32
    80001d72:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80001d74:	cd3ff0ef          	jal	80001a46 <myproc>
    80001d78:	892a                	mv	s2,a0
  sz = p->sz;
    80001d7a:	652c                	ld	a1,72(a0)
  if(n > 0){
    80001d7c:	02905963          	blez	s1,80001dae <growproc+0x48>
    if(sz + n > TRAPFRAME) {
    80001d80:	00b48633          	add	a2,s1,a1
    80001d84:	020007b7          	lui	a5,0x2000
    80001d88:	17fd                	addi	a5,a5,-1 # 1ffffff <_entry-0x7e000001>
    80001d8a:	07b6                	slli	a5,a5,0xd
    80001d8c:	02c7ea63          	bltu	a5,a2,80001dc0 <growproc+0x5a>
    if((sz = uvmalloc(p->pagetable, sz, sz + n, PTE_W)) == 0) {
    80001d90:	4691                	li	a3,4
    80001d92:	6928                	ld	a0,80(a0)
    80001d94:	d68ff0ef          	jal	800012fc <uvmalloc>
    80001d98:	85aa                	mv	a1,a0
    80001d9a:	c50d                	beqz	a0,80001dc4 <growproc+0x5e>
  p->sz = sz;
    80001d9c:	04b93423          	sd	a1,72(s2)
  return 0;
    80001da0:	4501                	li	a0,0
}
    80001da2:	60e2                	ld	ra,24(sp)
    80001da4:	6442                	ld	s0,16(sp)
    80001da6:	64a2                	ld	s1,8(sp)
    80001da8:	6902                	ld	s2,0(sp)
    80001daa:	6105                	addi	sp,sp,32
    80001dac:	8082                	ret
  } else if(n < 0){
    80001dae:	fe04d7e3          	bgez	s1,80001d9c <growproc+0x36>
    sz = uvmdealloc(p->pagetable, sz, sz + n);
    80001db2:	00b48633          	add	a2,s1,a1
    80001db6:	6928                	ld	a0,80(a0)
    80001db8:	d00ff0ef          	jal	800012b8 <uvmdealloc>
    80001dbc:	85aa                	mv	a1,a0
    80001dbe:	bff9                	j	80001d9c <growproc+0x36>
      return -1;
    80001dc0:	557d                	li	a0,-1
    80001dc2:	b7c5                	j	80001da2 <growproc+0x3c>
      return -1;
    80001dc4:	557d                	li	a0,-1
    80001dc6:	bff1                	j	80001da2 <growproc+0x3c>

0000000080001dc8 <kfork>:
{
    80001dc8:	7139                	addi	sp,sp,-64
    80001dca:	fc06                	sd	ra,56(sp)
    80001dcc:	f822                	sd	s0,48(sp)
    80001dce:	f426                	sd	s1,40(sp)
    80001dd0:	ec4e                	sd	s3,24(sp)
    80001dd2:	0080                	addi	s0,sp,64
  struct proc *p = myproc();
    80001dd4:	c73ff0ef          	jal	80001a46 <myproc>
    80001dd8:	89aa                	mv	s3,a0
  if((np = allocproc()) == 0){
    80001dda:	e9fff0ef          	jal	80001c78 <allocproc>
    80001dde:	14050763          	beqz	a0,80001f2c <kfork+0x164>
    80001de2:	e852                	sd	s4,16(sp)
    80001de4:	8a2a                	mv	s4,a0
  if(uvmcopy(p->pagetable, np->pagetable, p->sz) < 0){
    80001de6:	0489b603          	ld	a2,72(s3)
    80001dea:	692c                	ld	a1,80(a0)
    80001dec:	0509b503          	ld	a0,80(s3)
    80001df0:	e44ff0ef          	jal	80001434 <uvmcopy>
    80001df4:	0a054563          	bltz	a0,80001e9e <kfork+0xd6>
    80001df8:	f04a                	sd	s2,32(sp)
    80001dfa:	e456                	sd	s5,8(sp)
  np->sz = p->sz;
    80001dfc:	0489b783          	ld	a5,72(s3)
    80001e00:	04fa3423          	sd	a5,72(s4)
  np->nsegs = p->nsegs;
    80001e04:	3e09a783          	lw	a5,992(s3)
    80001e08:	3efa2023          	sw	a5,992(s4)
  for(int si = 0; si < p->nsegs; si++){
    80001e0c:	3e09a783          	lw	a5,992(s3)
    80001e10:	02f05c63          	blez	a5,80001e48 <kfork+0x80>
    80001e14:	16098713          	addi	a4,s3,352
    80001e18:	160a0793          	addi	a5,s4,352
    80001e1c:	4681                	li	a3,0
    np->segs[si] = p->segs[si];
    80001e1e:	00073803          	ld	a6,0(a4) # 1000 <_entry-0x7ffff000>
    80001e22:	6708                	ld	a0,8(a4)
    80001e24:	6b0c                	ld	a1,16(a4)
    80001e26:	6f10                	ld	a2,24(a4)
    80001e28:	0107b023          	sd	a6,0(a5)
    80001e2c:	e788                	sd	a0,8(a5)
    80001e2e:	eb8c                	sd	a1,16(a5)
    80001e30:	ef90                	sd	a2,24(a5)
    80001e32:	7310                	ld	a2,32(a4)
    80001e34:	f390                	sd	a2,32(a5)
  for(int si = 0; si < p->nsegs; si++){
    80001e36:	2685                	addiw	a3,a3,1
    80001e38:	02870713          	addi	a4,a4,40
    80001e3c:	02878793          	addi	a5,a5,40
    80001e40:	3e09a603          	lw	a2,992(s3)
    80001e44:	fcc6cde3          	blt	a3,a2,80001e1e <kfork+0x56>
  if(p->elf){
    80001e48:	1589b503          	ld	a0,344(s3)
    80001e4c:	c509                	beqz	a0,80001e56 <kfork+0x8e>
    np->elf = idup(p->elf);
    80001e4e:	526010ef          	jal	80003374 <idup>
    80001e52:	14aa3c23          	sd	a0,344(s4)
  np->stackbase = p->stackbase;
    80001e56:	3e89b783          	ld	a5,1000(s3)
    80001e5a:	3efa3423          	sd	a5,1000(s4)
  *(np->trapframe) = *(p->trapframe);
    80001e5e:	0589b683          	ld	a3,88(s3)
    80001e62:	87b6                	mv	a5,a3
    80001e64:	058a3703          	ld	a4,88(s4)
    80001e68:	12068693          	addi	a3,a3,288
    80001e6c:	6388                	ld	a0,0(a5)
    80001e6e:	678c                	ld	a1,8(a5)
    80001e70:	6b90                	ld	a2,16(a5)
    80001e72:	e308                	sd	a0,0(a4)
    80001e74:	e70c                	sd	a1,8(a4)
    80001e76:	eb10                	sd	a2,16(a4)
    80001e78:	6f90                	ld	a2,24(a5)
    80001e7a:	ef10                	sd	a2,24(a4)
    80001e7c:	02078793          	addi	a5,a5,32
    80001e80:	02070713          	addi	a4,a4,32
    80001e84:	fed794e3          	bne	a5,a3,80001e6c <kfork+0xa4>
  np->trapframe->a0 = 0;
    80001e88:	058a3783          	ld	a5,88(s4)
    80001e8c:	0607b823          	sd	zero,112(a5)
  for(i = 0; i < NOFILE; i++)
    80001e90:	0d098493          	addi	s1,s3,208
    80001e94:	0d0a0913          	addi	s2,s4,208
    80001e98:	15098a93          	addi	s5,s3,336
    80001e9c:	a831                	j	80001eb8 <kfork+0xf0>
    freeproc(np);
    80001e9e:	8552                	mv	a0,s4
    80001ea0:	d7bff0ef          	jal	80001c1a <freeproc>
    release(&np->lock);
    80001ea4:	8552                	mv	a0,s4
    80001ea6:	e17fe0ef          	jal	80000cbc <release>
    return -1;
    80001eaa:	54fd                	li	s1,-1
    80001eac:	6a42                	ld	s4,16(sp)
    80001eae:	a885                	j	80001f1e <kfork+0x156>
  for(i = 0; i < NOFILE; i++)
    80001eb0:	04a1                	addi	s1,s1,8
    80001eb2:	0921                	addi	s2,s2,8
    80001eb4:	01548963          	beq	s1,s5,80001ec6 <kfork+0xfe>
    if(p->ofile[i])
    80001eb8:	6088                	ld	a0,0(s1)
    80001eba:	d97d                	beqz	a0,80001eb0 <kfork+0xe8>
      np->ofile[i] = filedup(p->ofile[i]);
    80001ebc:	2d8020ef          	jal	80004194 <filedup>
    80001ec0:	00a93023          	sd	a0,0(s2)
    80001ec4:	b7f5                	j	80001eb0 <kfork+0xe8>
  np->cwd = idup(p->cwd);
    80001ec6:	1509b503          	ld	a0,336(s3)
    80001eca:	4aa010ef          	jal	80003374 <idup>
    80001ece:	14aa3823          	sd	a0,336(s4)
  safestrcpy(np->name, p->name, sizeof(p->name));
    80001ed2:	4641                	li	a2,16
    80001ed4:	3f098593          	addi	a1,s3,1008
    80001ed8:	3f0a0513          	addi	a0,s4,1008
    80001edc:	f71fe0ef          	jal	80000e4c <safestrcpy>
  pid = np->pid;
    80001ee0:	030a2483          	lw	s1,48(s4)
  release(&np->lock);
    80001ee4:	8552                	mv	a0,s4
    80001ee6:	dd7fe0ef          	jal	80000cbc <release>
  acquire(&wait_lock);
    80001eea:	0000e517          	auipc	a0,0xe
    80001eee:	a6650513          	addi	a0,a0,-1434 # 8000f950 <wait_lock>
    80001ef2:	d37fe0ef          	jal	80000c28 <acquire>
  np->parent = p;
    80001ef6:	033a3c23          	sd	s3,56(s4)
  release(&wait_lock);
    80001efa:	0000e517          	auipc	a0,0xe
    80001efe:	a5650513          	addi	a0,a0,-1450 # 8000f950 <wait_lock>
    80001f02:	dbbfe0ef          	jal	80000cbc <release>
  acquire(&np->lock);
    80001f06:	8552                	mv	a0,s4
    80001f08:	d21fe0ef          	jal	80000c28 <acquire>
  np->state = RUNNABLE;
    80001f0c:	478d                	li	a5,3
    80001f0e:	00fa2c23          	sw	a5,24(s4)
  release(&np->lock);
    80001f12:	8552                	mv	a0,s4
    80001f14:	da9fe0ef          	jal	80000cbc <release>
  return pid;
    80001f18:	7902                	ld	s2,32(sp)
    80001f1a:	6a42                	ld	s4,16(sp)
    80001f1c:	6aa2                	ld	s5,8(sp)
}
    80001f1e:	8526                	mv	a0,s1
    80001f20:	70e2                	ld	ra,56(sp)
    80001f22:	7442                	ld	s0,48(sp)
    80001f24:	74a2                	ld	s1,40(sp)
    80001f26:	69e2                	ld	s3,24(sp)
    80001f28:	6121                	addi	sp,sp,64
    80001f2a:	8082                	ret
    return -1;
    80001f2c:	54fd                	li	s1,-1
    80001f2e:	bfc5                	j	80001f1e <kfork+0x156>

0000000080001f30 <scheduler>:
{
    80001f30:	715d                	addi	sp,sp,-80
    80001f32:	e486                	sd	ra,72(sp)
    80001f34:	e0a2                	sd	s0,64(sp)
    80001f36:	fc26                	sd	s1,56(sp)
    80001f38:	f84a                	sd	s2,48(sp)
    80001f3a:	f44e                	sd	s3,40(sp)
    80001f3c:	f052                	sd	s4,32(sp)
    80001f3e:	ec56                	sd	s5,24(sp)
    80001f40:	e85a                	sd	s6,16(sp)
    80001f42:	e45e                	sd	s7,8(sp)
    80001f44:	e062                	sd	s8,0(sp)
    80001f46:	0880                	addi	s0,sp,80
    80001f48:	8792                	mv	a5,tp
  int id = r_tp();
    80001f4a:	2781                	sext.w	a5,a5
  c->proc = 0;
    80001f4c:	00779b13          	slli	s6,a5,0x7
    80001f50:	0000e717          	auipc	a4,0xe
    80001f54:	9e870713          	addi	a4,a4,-1560 # 8000f938 <pid_lock>
    80001f58:	975a                	add	a4,a4,s6
    80001f5a:	02073823          	sd	zero,48(a4)
        swtch(&c->context, &p->context);
    80001f5e:	0000e717          	auipc	a4,0xe
    80001f62:	a1270713          	addi	a4,a4,-1518 # 8000f970 <cpus+0x8>
    80001f66:	9b3a                	add	s6,s6,a4
        p->state = RUNNING;
    80001f68:	4c11                	li	s8,4
        c->proc = p;
    80001f6a:	079e                	slli	a5,a5,0x7
    80001f6c:	0000ea17          	auipc	s4,0xe
    80001f70:	9cca0a13          	addi	s4,s4,-1588 # 8000f938 <pid_lock>
    80001f74:	9a3e                	add	s4,s4,a5
        found = 1;
    80001f76:	4b85                	li	s7,1
    80001f78:	a83d                	j	80001fb6 <scheduler+0x86>
      release(&p->lock);
    80001f7a:	8526                	mv	a0,s1
    80001f7c:	d41fe0ef          	jal	80000cbc <release>
    for(p = proc; p < &proc[NPROC]; p++) {
    80001f80:	40048493          	addi	s1,s1,1024
    80001f84:	03248563          	beq	s1,s2,80001fae <scheduler+0x7e>
      acquire(&p->lock);
    80001f88:	8526                	mv	a0,s1
    80001f8a:	c9ffe0ef          	jal	80000c28 <acquire>
      if(p->state == RUNNABLE) {
    80001f8e:	4c9c                	lw	a5,24(s1)
    80001f90:	ff3795e3          	bne	a5,s3,80001f7a <scheduler+0x4a>
        p->state = RUNNING;
    80001f94:	0184ac23          	sw	s8,24(s1)
        c->proc = p;
    80001f98:	029a3823          	sd	s1,48(s4)
        swtch(&c->context, &p->context);
    80001f9c:	06048593          	addi	a1,s1,96
    80001fa0:	855a                	mv	a0,s6
    80001fa2:	5ba000ef          	jal	8000255c <swtch>
        c->proc = 0;
    80001fa6:	020a3823          	sd	zero,48(s4)
        found = 1;
    80001faa:	8ade                	mv	s5,s7
    80001fac:	b7f9                	j	80001f7a <scheduler+0x4a>
    if(found == 0) {
    80001fae:	000a9463          	bnez	s5,80001fb6 <scheduler+0x86>
      asm volatile("wfi");
    80001fb2:	10500073          	wfi
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001fb6:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    80001fba:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001fbe:	10079073          	csrw	sstatus,a5
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80001fc2:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80001fc6:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80001fc8:	10079073          	csrw	sstatus,a5
    int found = 0;
    80001fcc:	4a81                	li	s5,0
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fce:	0000e497          	auipc	s1,0xe
    80001fd2:	d9a48493          	addi	s1,s1,-614 # 8000fd68 <proc>
      if(p->state == RUNNABLE) {
    80001fd6:	498d                	li	s3,3
    for(p = proc; p < &proc[NPROC]; p++) {
    80001fd8:	0001e917          	auipc	s2,0x1e
    80001fdc:	d9090913          	addi	s2,s2,-624 # 8001fd68 <tickslock>
    80001fe0:	b765                	j	80001f88 <scheduler+0x58>

0000000080001fe2 <sched>:
{
    80001fe2:	7179                	addi	sp,sp,-48
    80001fe4:	f406                	sd	ra,40(sp)
    80001fe6:	f022                	sd	s0,32(sp)
    80001fe8:	ec26                	sd	s1,24(sp)
    80001fea:	e84a                	sd	s2,16(sp)
    80001fec:	e44e                	sd	s3,8(sp)
    80001fee:	1800                	addi	s0,sp,48
  struct proc *p = myproc();
    80001ff0:	a57ff0ef          	jal	80001a46 <myproc>
    80001ff4:	84aa                	mv	s1,a0
  if(!holding(&p->lock))
    80001ff6:	bc3fe0ef          	jal	80000bb8 <holding>
    80001ffa:	c935                	beqz	a0,8000206e <sched+0x8c>
  asm volatile("mv %0, tp" : "=r" (x) );
    80001ffc:	8792                	mv	a5,tp
  if(mycpu()->noff != 1)
    80001ffe:	2781                	sext.w	a5,a5
    80002000:	079e                	slli	a5,a5,0x7
    80002002:	0000e717          	auipc	a4,0xe
    80002006:	93670713          	addi	a4,a4,-1738 # 8000f938 <pid_lock>
    8000200a:	97ba                	add	a5,a5,a4
    8000200c:	0a87a703          	lw	a4,168(a5)
    80002010:	4785                	li	a5,1
    80002012:	06f71463          	bne	a4,a5,8000207a <sched+0x98>
  if(p->state == RUNNING)
    80002016:	4c98                	lw	a4,24(s1)
    80002018:	4791                	li	a5,4
    8000201a:	06f70663          	beq	a4,a5,80002086 <sched+0xa4>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    8000201e:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    80002022:	8b89                	andi	a5,a5,2
  if(intr_get())
    80002024:	e7bd                	bnez	a5,80002092 <sched+0xb0>
  asm volatile("mv %0, tp" : "=r" (x) );
    80002026:	8792                	mv	a5,tp
  intena = mycpu()->intena;
    80002028:	0000e917          	auipc	s2,0xe
    8000202c:	91090913          	addi	s2,s2,-1776 # 8000f938 <pid_lock>
    80002030:	2781                	sext.w	a5,a5
    80002032:	079e                	slli	a5,a5,0x7
    80002034:	97ca                	add	a5,a5,s2
    80002036:	0ac7a983          	lw	s3,172(a5)
    8000203a:	8792                	mv	a5,tp
  swtch(&p->context, &mycpu()->context);
    8000203c:	2781                	sext.w	a5,a5
    8000203e:	079e                	slli	a5,a5,0x7
    80002040:	07a1                	addi	a5,a5,8
    80002042:	0000e597          	auipc	a1,0xe
    80002046:	92658593          	addi	a1,a1,-1754 # 8000f968 <cpus>
    8000204a:	95be                	add	a1,a1,a5
    8000204c:	06048513          	addi	a0,s1,96
    80002050:	50c000ef          	jal	8000255c <swtch>
    80002054:	8792                	mv	a5,tp
  mycpu()->intena = intena;
    80002056:	2781                	sext.w	a5,a5
    80002058:	079e                	slli	a5,a5,0x7
    8000205a:	993e                	add	s2,s2,a5
    8000205c:	0b392623          	sw	s3,172(s2)
}
    80002060:	70a2                	ld	ra,40(sp)
    80002062:	7402                	ld	s0,32(sp)
    80002064:	64e2                	ld	s1,24(sp)
    80002066:	6942                	ld	s2,16(sp)
    80002068:	69a2                	ld	s3,8(sp)
    8000206a:	6145                	addi	sp,sp,48
    8000206c:	8082                	ret
    panic("sched p->lock");
    8000206e:	00005517          	auipc	a0,0x5
    80002072:	12a50513          	addi	a0,a0,298 # 80007198 <etext+0x198>
    80002076:	faefe0ef          	jal	80000824 <panic>
    panic("sched locks");
    8000207a:	00005517          	auipc	a0,0x5
    8000207e:	12e50513          	addi	a0,a0,302 # 800071a8 <etext+0x1a8>
    80002082:	fa2fe0ef          	jal	80000824 <panic>
    panic("sched RUNNING");
    80002086:	00005517          	auipc	a0,0x5
    8000208a:	13250513          	addi	a0,a0,306 # 800071b8 <etext+0x1b8>
    8000208e:	f96fe0ef          	jal	80000824 <panic>
    panic("sched interruptible"); 
    80002092:	00005517          	auipc	a0,0x5
    80002096:	13650513          	addi	a0,a0,310 # 800071c8 <etext+0x1c8>
    8000209a:	f8afe0ef          	jal	80000824 <panic>

000000008000209e <yield>:
{
    8000209e:	1101                	addi	sp,sp,-32
    800020a0:	ec06                	sd	ra,24(sp)
    800020a2:	e822                	sd	s0,16(sp)
    800020a4:	e426                	sd	s1,8(sp)
    800020a6:	1000                	addi	s0,sp,32
  struct proc *p = myproc();
    800020a8:	99fff0ef          	jal	80001a46 <myproc>
    800020ac:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800020ae:	b7bfe0ef          	jal	80000c28 <acquire>
  p->state = RUNNABLE;
    800020b2:	478d                	li	a5,3
    800020b4:	cc9c                	sw	a5,24(s1)
  sched();
    800020b6:	f2dff0ef          	jal	80001fe2 <sched>
  release(&p->lock);
    800020ba:	8526                	mv	a0,s1
    800020bc:	c01fe0ef          	jal	80000cbc <release>
}
    800020c0:	60e2                	ld	ra,24(sp)
    800020c2:	6442                	ld	s0,16(sp)
    800020c4:	64a2                	ld	s1,8(sp)
    800020c6:	6105                	addi	sp,sp,32
    800020c8:	8082                	ret

00000000800020ca <sleep>:

// Sleep on channel chan, releasing condition lock lk.
// Re-acquires lk when awakened.
void
sleep(void *chan, struct spinlock *lk)
{
    800020ca:	7179                	addi	sp,sp,-48
    800020cc:	f406                	sd	ra,40(sp)
    800020ce:	f022                	sd	s0,32(sp)
    800020d0:	ec26                	sd	s1,24(sp)
    800020d2:	e84a                	sd	s2,16(sp)
    800020d4:	e44e                	sd	s3,8(sp)
    800020d6:	1800                	addi	s0,sp,48
    800020d8:	89aa                	mv	s3,a0
    800020da:	892e                	mv	s2,a1
  struct proc *p = myproc();
    800020dc:	96bff0ef          	jal	80001a46 <myproc>
    800020e0:	84aa                	mv	s1,a0
  // Once we hold p->lock, we can be
  // guaranteed that we won't miss any wakeup
  // (wakeup locks p->lock),
  // so it's okay to release lk.

  acquire(&p->lock);  //DOC: sleeplock1
    800020e2:	b47fe0ef          	jal	80000c28 <acquire>
  release(lk);
    800020e6:	854a                	mv	a0,s2
    800020e8:	bd5fe0ef          	jal	80000cbc <release>

  // Go to sleep.
  p->chan = chan;
    800020ec:	0334b023          	sd	s3,32(s1)
  p->state = SLEEPING;
    800020f0:	4789                	li	a5,2
    800020f2:	cc9c                	sw	a5,24(s1)

  sched();
    800020f4:	eefff0ef          	jal	80001fe2 <sched>

  // Tidy up.
  p->chan = 0;
    800020f8:	0204b023          	sd	zero,32(s1)

  // Reacquire original lock.
  release(&p->lock);
    800020fc:	8526                	mv	a0,s1
    800020fe:	bbffe0ef          	jal	80000cbc <release>
  acquire(lk);
    80002102:	854a                	mv	a0,s2
    80002104:	b25fe0ef          	jal	80000c28 <acquire>
}
    80002108:	70a2                	ld	ra,40(sp)
    8000210a:	7402                	ld	s0,32(sp)
    8000210c:	64e2                	ld	s1,24(sp)
    8000210e:	6942                	ld	s2,16(sp)
    80002110:	69a2                	ld	s3,8(sp)
    80002112:	6145                	addi	sp,sp,48
    80002114:	8082                	ret

0000000080002116 <wakeup>:

// Wake up all processes sleeping on channel chan.
// Caller should hold the condition lock.
void
wakeup(void *chan)
{
    80002116:	7139                	addi	sp,sp,-64
    80002118:	fc06                	sd	ra,56(sp)
    8000211a:	f822                	sd	s0,48(sp)
    8000211c:	f426                	sd	s1,40(sp)
    8000211e:	f04a                	sd	s2,32(sp)
    80002120:	ec4e                	sd	s3,24(sp)
    80002122:	e852                	sd	s4,16(sp)
    80002124:	e456                	sd	s5,8(sp)
    80002126:	0080                	addi	s0,sp,64
    80002128:	8a2a                	mv	s4,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++) {
    8000212a:	0000e497          	auipc	s1,0xe
    8000212e:	c3e48493          	addi	s1,s1,-962 # 8000fd68 <proc>
    if(p != myproc()){
      acquire(&p->lock);
      if(p->state == SLEEPING && p->chan == chan) {
    80002132:	4989                	li	s3,2
        p->state = RUNNABLE;
    80002134:	4a8d                	li	s5,3
  for(p = proc; p < &proc[NPROC]; p++) {
    80002136:	0001e917          	auipc	s2,0x1e
    8000213a:	c3290913          	addi	s2,s2,-974 # 8001fd68 <tickslock>
    8000213e:	a801                	j	8000214e <wakeup+0x38>
      }
      release(&p->lock);
    80002140:	8526                	mv	a0,s1
    80002142:	b7bfe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++) {
    80002146:	40048493          	addi	s1,s1,1024
    8000214a:	03248263          	beq	s1,s2,8000216e <wakeup+0x58>
    if(p != myproc()){
    8000214e:	8f9ff0ef          	jal	80001a46 <myproc>
    80002152:	fe950ae3          	beq	a0,s1,80002146 <wakeup+0x30>
      acquire(&p->lock);
    80002156:	8526                	mv	a0,s1
    80002158:	ad1fe0ef          	jal	80000c28 <acquire>
      if(p->state == SLEEPING && p->chan == chan) {
    8000215c:	4c9c                	lw	a5,24(s1)
    8000215e:	ff3791e3          	bne	a5,s3,80002140 <wakeup+0x2a>
    80002162:	709c                	ld	a5,32(s1)
    80002164:	fd479ee3          	bne	a5,s4,80002140 <wakeup+0x2a>
        p->state = RUNNABLE;
    80002168:	0154ac23          	sw	s5,24(s1)
    8000216c:	bfd1                	j	80002140 <wakeup+0x2a>
    }
  }
}
    8000216e:	70e2                	ld	ra,56(sp)
    80002170:	7442                	ld	s0,48(sp)
    80002172:	74a2                	ld	s1,40(sp)
    80002174:	7902                	ld	s2,32(sp)
    80002176:	69e2                	ld	s3,24(sp)
    80002178:	6a42                	ld	s4,16(sp)
    8000217a:	6aa2                	ld	s5,8(sp)
    8000217c:	6121                	addi	sp,sp,64
    8000217e:	8082                	ret

0000000080002180 <reparent>:
{
    80002180:	7179                	addi	sp,sp,-48
    80002182:	f406                	sd	ra,40(sp)
    80002184:	f022                	sd	s0,32(sp)
    80002186:	ec26                	sd	s1,24(sp)
    80002188:	e84a                	sd	s2,16(sp)
    8000218a:	e44e                	sd	s3,8(sp)
    8000218c:	e052                	sd	s4,0(sp)
    8000218e:	1800                	addi	s0,sp,48
    80002190:	892a                	mv	s2,a0
  for(pp = proc; pp < &proc[NPROC]; pp++){
    80002192:	0000e497          	auipc	s1,0xe
    80002196:	bd648493          	addi	s1,s1,-1066 # 8000fd68 <proc>
      pp->parent = initproc;
    8000219a:	00005a17          	auipc	s4,0x5
    8000219e:	696a0a13          	addi	s4,s4,1686 # 80007830 <initproc>
  for(pp = proc; pp < &proc[NPROC]; pp++){
    800021a2:	0001e997          	auipc	s3,0x1e
    800021a6:	bc698993          	addi	s3,s3,-1082 # 8001fd68 <tickslock>
    800021aa:	a029                	j	800021b4 <reparent+0x34>
    800021ac:	40048493          	addi	s1,s1,1024
    800021b0:	01348b63          	beq	s1,s3,800021c6 <reparent+0x46>
    if(pp->parent == p){
    800021b4:	7c9c                	ld	a5,56(s1)
    800021b6:	ff279be3          	bne	a5,s2,800021ac <reparent+0x2c>
      pp->parent = initproc;
    800021ba:	000a3503          	ld	a0,0(s4)
    800021be:	fc88                	sd	a0,56(s1)
      wakeup(initproc);
    800021c0:	f57ff0ef          	jal	80002116 <wakeup>
    800021c4:	b7e5                	j	800021ac <reparent+0x2c>
}
    800021c6:	70a2                	ld	ra,40(sp)
    800021c8:	7402                	ld	s0,32(sp)
    800021ca:	64e2                	ld	s1,24(sp)
    800021cc:	6942                	ld	s2,16(sp)
    800021ce:	69a2                	ld	s3,8(sp)
    800021d0:	6a02                	ld	s4,0(sp)
    800021d2:	6145                	addi	sp,sp,48
    800021d4:	8082                	ret

00000000800021d6 <kexit>:
{
    800021d6:	7179                	addi	sp,sp,-48
    800021d8:	f406                	sd	ra,40(sp)
    800021da:	f022                	sd	s0,32(sp)
    800021dc:	ec26                	sd	s1,24(sp)
    800021de:	e84a                	sd	s2,16(sp)
    800021e0:	e44e                	sd	s3,8(sp)
    800021e2:	e052                	sd	s4,0(sp)
    800021e4:	1800                	addi	s0,sp,48
    800021e6:	8a2a                	mv	s4,a0
  struct proc *p = myproc();
    800021e8:	85fff0ef          	jal	80001a46 <myproc>
    800021ec:	89aa                	mv	s3,a0
  if(p == initproc)
    800021ee:	00005797          	auipc	a5,0x5
    800021f2:	6427b783          	ld	a5,1602(a5) # 80007830 <initproc>
    800021f6:	0d050493          	addi	s1,a0,208
    800021fa:	15050913          	addi	s2,a0,336
    800021fe:	00a79b63          	bne	a5,a0,80002214 <kexit+0x3e>
    panic("init exiting");
    80002202:	00005517          	auipc	a0,0x5
    80002206:	fde50513          	addi	a0,a0,-34 # 800071e0 <etext+0x1e0>
    8000220a:	e1afe0ef          	jal	80000824 <panic>
  for(int fd = 0; fd < NOFILE; fd++){
    8000220e:	04a1                	addi	s1,s1,8
    80002210:	01248963          	beq	s1,s2,80002222 <kexit+0x4c>
    if(p->ofile[fd]){
    80002214:	6088                	ld	a0,0(s1)
    80002216:	dd65                	beqz	a0,8000220e <kexit+0x38>
      fileclose(f);
    80002218:	7c3010ef          	jal	800041da <fileclose>
      p->ofile[fd] = 0;
    8000221c:	0004b023          	sd	zero,0(s1)
    80002220:	b7fd                	j	8000220e <kexit+0x38>
  begin_op();
    80002222:	395010ef          	jal	80003db6 <begin_op>
  iput(p->cwd);
    80002226:	1509b503          	ld	a0,336(s3)
    8000222a:	302010ef          	jal	8000352c <iput>
  end_op();
    8000222e:	3f9010ef          	jal	80003e26 <end_op>
  p->cwd = 0;
    80002232:	1409b823          	sd	zero,336(s3)
  acquire(&wait_lock);
    80002236:	0000d517          	auipc	a0,0xd
    8000223a:	71a50513          	addi	a0,a0,1818 # 8000f950 <wait_lock>
    8000223e:	9ebfe0ef          	jal	80000c28 <acquire>
  reparent(p);
    80002242:	854e                	mv	a0,s3
    80002244:	f3dff0ef          	jal	80002180 <reparent>
  wakeup(p->parent);
    80002248:	0389b503          	ld	a0,56(s3)
    8000224c:	ecbff0ef          	jal	80002116 <wakeup>
  acquire(&p->lock);
    80002250:	854e                	mv	a0,s3
    80002252:	9d7fe0ef          	jal	80000c28 <acquire>
  p->xstate = status;
    80002256:	0349a623          	sw	s4,44(s3)
  p->state = ZOMBIE;
    8000225a:	4795                	li	a5,5
    8000225c:	00f9ac23          	sw	a5,24(s3)
  release(&wait_lock);
    80002260:	0000d517          	auipc	a0,0xd
    80002264:	6f050513          	addi	a0,a0,1776 # 8000f950 <wait_lock>
    80002268:	a55fe0ef          	jal	80000cbc <release>
  sched();
    8000226c:	d77ff0ef          	jal	80001fe2 <sched>
  panic("zombie exit");
    80002270:	00005517          	auipc	a0,0x5
    80002274:	f8050513          	addi	a0,a0,-128 # 800071f0 <etext+0x1f0>
    80002278:	dacfe0ef          	jal	80000824 <panic>

000000008000227c <kkill>:
// Kill the process with the given pid.
// The victim won't exit until it tries to return
// to user space (see usertrap() in trap.c).
int
kkill(int pid)
{
    8000227c:	7179                	addi	sp,sp,-48
    8000227e:	f406                	sd	ra,40(sp)
    80002280:	f022                	sd	s0,32(sp)
    80002282:	ec26                	sd	s1,24(sp)
    80002284:	e84a                	sd	s2,16(sp)
    80002286:	e44e                	sd	s3,8(sp)
    80002288:	1800                	addi	s0,sp,48
    8000228a:	892a                	mv	s2,a0
  struct proc *p;

  for(p = proc; p < &proc[NPROC]; p++){
    8000228c:	0000e497          	auipc	s1,0xe
    80002290:	adc48493          	addi	s1,s1,-1316 # 8000fd68 <proc>
    80002294:	0001e997          	auipc	s3,0x1e
    80002298:	ad498993          	addi	s3,s3,-1324 # 8001fd68 <tickslock>
    acquire(&p->lock);
    8000229c:	8526                	mv	a0,s1
    8000229e:	98bfe0ef          	jal	80000c28 <acquire>
    if(p->pid == pid){
    800022a2:	589c                	lw	a5,48(s1)
    800022a4:	01278b63          	beq	a5,s2,800022ba <kkill+0x3e>
        p->state = RUNNABLE;
      }
      release(&p->lock);
      return 0;
    }
    release(&p->lock);
    800022a8:	8526                	mv	a0,s1
    800022aa:	a13fe0ef          	jal	80000cbc <release>
  for(p = proc; p < &proc[NPROC]; p++){
    800022ae:	40048493          	addi	s1,s1,1024
    800022b2:	ff3495e3          	bne	s1,s3,8000229c <kkill+0x20>
  }
  return -1;
    800022b6:	557d                	li	a0,-1
    800022b8:	a819                	j	800022ce <kkill+0x52>
      p->killed = 1;
    800022ba:	4785                	li	a5,1
    800022bc:	d49c                	sw	a5,40(s1)
      if(p->state == SLEEPING){
    800022be:	4c98                	lw	a4,24(s1)
    800022c0:	4789                	li	a5,2
    800022c2:	00f70d63          	beq	a4,a5,800022dc <kkill+0x60>
      release(&p->lock);
    800022c6:	8526                	mv	a0,s1
    800022c8:	9f5fe0ef          	jal	80000cbc <release>
      return 0;
    800022cc:	4501                	li	a0,0
}
    800022ce:	70a2                	ld	ra,40(sp)
    800022d0:	7402                	ld	s0,32(sp)
    800022d2:	64e2                	ld	s1,24(sp)
    800022d4:	6942                	ld	s2,16(sp)
    800022d6:	69a2                	ld	s3,8(sp)
    800022d8:	6145                	addi	sp,sp,48
    800022da:	8082                	ret
        p->state = RUNNABLE;
    800022dc:	478d                	li	a5,3
    800022de:	cc9c                	sw	a5,24(s1)
    800022e0:	b7dd                	j	800022c6 <kkill+0x4a>

00000000800022e2 <setkilled>:

void
setkilled(struct proc *p)
{
    800022e2:	1101                	addi	sp,sp,-32
    800022e4:	ec06                	sd	ra,24(sp)
    800022e6:	e822                	sd	s0,16(sp)
    800022e8:	e426                	sd	s1,8(sp)
    800022ea:	1000                	addi	s0,sp,32
    800022ec:	84aa                	mv	s1,a0
  acquire(&p->lock);
    800022ee:	93bfe0ef          	jal	80000c28 <acquire>
  p->killed = 1;
    800022f2:	4785                	li	a5,1
    800022f4:	d49c                	sw	a5,40(s1)
  release(&p->lock);
    800022f6:	8526                	mv	a0,s1
    800022f8:	9c5fe0ef          	jal	80000cbc <release>
}
    800022fc:	60e2                	ld	ra,24(sp)
    800022fe:	6442                	ld	s0,16(sp)
    80002300:	64a2                	ld	s1,8(sp)
    80002302:	6105                	addi	sp,sp,32
    80002304:	8082                	ret

0000000080002306 <killed>:

int
killed(struct proc *p)
{
    80002306:	1101                	addi	sp,sp,-32
    80002308:	ec06                	sd	ra,24(sp)
    8000230a:	e822                	sd	s0,16(sp)
    8000230c:	e426                	sd	s1,8(sp)
    8000230e:	e04a                	sd	s2,0(sp)
    80002310:	1000                	addi	s0,sp,32
    80002312:	84aa                	mv	s1,a0
  int k;
  
  acquire(&p->lock);
    80002314:	915fe0ef          	jal	80000c28 <acquire>
  k = p->killed;
    80002318:	549c                	lw	a5,40(s1)
    8000231a:	893e                	mv	s2,a5
  release(&p->lock);
    8000231c:	8526                	mv	a0,s1
    8000231e:	99ffe0ef          	jal	80000cbc <release>
  return k;
}
    80002322:	854a                	mv	a0,s2
    80002324:	60e2                	ld	ra,24(sp)
    80002326:	6442                	ld	s0,16(sp)
    80002328:	64a2                	ld	s1,8(sp)
    8000232a:	6902                	ld	s2,0(sp)
    8000232c:	6105                	addi	sp,sp,32
    8000232e:	8082                	ret

0000000080002330 <kwait>:
{
    80002330:	715d                	addi	sp,sp,-80
    80002332:	e486                	sd	ra,72(sp)
    80002334:	e0a2                	sd	s0,64(sp)
    80002336:	fc26                	sd	s1,56(sp)
    80002338:	f84a                	sd	s2,48(sp)
    8000233a:	f44e                	sd	s3,40(sp)
    8000233c:	f052                	sd	s4,32(sp)
    8000233e:	ec56                	sd	s5,24(sp)
    80002340:	e85a                	sd	s6,16(sp)
    80002342:	e45e                	sd	s7,8(sp)
    80002344:	0880                	addi	s0,sp,80
    80002346:	8baa                	mv	s7,a0
  struct proc *p = myproc();
    80002348:	efeff0ef          	jal	80001a46 <myproc>
    8000234c:	892a                	mv	s2,a0
  acquire(&wait_lock);
    8000234e:	0000d517          	auipc	a0,0xd
    80002352:	60250513          	addi	a0,a0,1538 # 8000f950 <wait_lock>
    80002356:	8d3fe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    8000235a:	4a15                	li	s4,5
        havekids = 1;
    8000235c:	4a85                	li	s5,1
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000235e:	0001e997          	auipc	s3,0x1e
    80002362:	a0a98993          	addi	s3,s3,-1526 # 8001fd68 <tickslock>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002366:	0000db17          	auipc	s6,0xd
    8000236a:	5eab0b13          	addi	s6,s6,1514 # 8000f950 <wait_lock>
    8000236e:	a869                	j	80002408 <kwait+0xd8>
          pid = pp->pid;
    80002370:	0304a983          	lw	s3,48(s1)
          if(addr != 0 && copyout(p->pagetable, addr, (char *)&pp->xstate,
    80002374:	000b8c63          	beqz	s7,8000238c <kwait+0x5c>
    80002378:	4691                	li	a3,4
    8000237a:	02c48613          	addi	a2,s1,44
    8000237e:	85de                	mv	a1,s7
    80002380:	05093503          	ld	a0,80(s2)
    80002384:	c2cff0ef          	jal	800017b0 <copyout>
    80002388:	02054a63          	bltz	a0,800023bc <kwait+0x8c>
          freeproc(pp);
    8000238c:	8526                	mv	a0,s1
    8000238e:	88dff0ef          	jal	80001c1a <freeproc>
          release(&pp->lock);
    80002392:	8526                	mv	a0,s1
    80002394:	929fe0ef          	jal	80000cbc <release>
          release(&wait_lock);
    80002398:	0000d517          	auipc	a0,0xd
    8000239c:	5b850513          	addi	a0,a0,1464 # 8000f950 <wait_lock>
    800023a0:	91dfe0ef          	jal	80000cbc <release>
}
    800023a4:	854e                	mv	a0,s3
    800023a6:	60a6                	ld	ra,72(sp)
    800023a8:	6406                	ld	s0,64(sp)
    800023aa:	74e2                	ld	s1,56(sp)
    800023ac:	7942                	ld	s2,48(sp)
    800023ae:	79a2                	ld	s3,40(sp)
    800023b0:	7a02                	ld	s4,32(sp)
    800023b2:	6ae2                	ld	s5,24(sp)
    800023b4:	6b42                	ld	s6,16(sp)
    800023b6:	6ba2                	ld	s7,8(sp)
    800023b8:	6161                	addi	sp,sp,80
    800023ba:	8082                	ret
            release(&pp->lock);
    800023bc:	8526                	mv	a0,s1
    800023be:	8fffe0ef          	jal	80000cbc <release>
            release(&wait_lock);
    800023c2:	0000d517          	auipc	a0,0xd
    800023c6:	58e50513          	addi	a0,a0,1422 # 8000f950 <wait_lock>
    800023ca:	8f3fe0ef          	jal	80000cbc <release>
            return -1;
    800023ce:	59fd                	li	s3,-1
    800023d0:	bfd1                	j	800023a4 <kwait+0x74>
    for(pp = proc; pp < &proc[NPROC]; pp++){
    800023d2:	40048493          	addi	s1,s1,1024
    800023d6:	03348063          	beq	s1,s3,800023f6 <kwait+0xc6>
      if(pp->parent == p){
    800023da:	7c9c                	ld	a5,56(s1)
    800023dc:	ff279be3          	bne	a5,s2,800023d2 <kwait+0xa2>
        acquire(&pp->lock);
    800023e0:	8526                	mv	a0,s1
    800023e2:	847fe0ef          	jal	80000c28 <acquire>
        if(pp->state == ZOMBIE){
    800023e6:	4c9c                	lw	a5,24(s1)
    800023e8:	f94784e3          	beq	a5,s4,80002370 <kwait+0x40>
        release(&pp->lock);
    800023ec:	8526                	mv	a0,s1
    800023ee:	8cffe0ef          	jal	80000cbc <release>
        havekids = 1;
    800023f2:	8756                	mv	a4,s5
    800023f4:	bff9                	j	800023d2 <kwait+0xa2>
    if(!havekids || killed(p)){
    800023f6:	cf19                	beqz	a4,80002414 <kwait+0xe4>
    800023f8:	854a                	mv	a0,s2
    800023fa:	f0dff0ef          	jal	80002306 <killed>
    800023fe:	e919                	bnez	a0,80002414 <kwait+0xe4>
    sleep(p, &wait_lock);  //DOC: wait-sleep
    80002400:	85da                	mv	a1,s6
    80002402:	854a                	mv	a0,s2
    80002404:	cc7ff0ef          	jal	800020ca <sleep>
    havekids = 0;
    80002408:	4701                	li	a4,0
    for(pp = proc; pp < &proc[NPROC]; pp++){
    8000240a:	0000e497          	auipc	s1,0xe
    8000240e:	95e48493          	addi	s1,s1,-1698 # 8000fd68 <proc>
    80002412:	b7e1                	j	800023da <kwait+0xaa>
      release(&wait_lock);
    80002414:	0000d517          	auipc	a0,0xd
    80002418:	53c50513          	addi	a0,a0,1340 # 8000f950 <wait_lock>
    8000241c:	8a1fe0ef          	jal	80000cbc <release>
      return -1;
    80002420:	59fd                	li	s3,-1
    80002422:	b749                	j	800023a4 <kwait+0x74>

0000000080002424 <either_copyout>:
// Copy to either a user address, or kernel address,
// depending on usr_dst.
// Returns 0 on success, -1 on error.
int
either_copyout(int user_dst, uint64 dst, void *src, uint64 len)
{
    80002424:	7179                	addi	sp,sp,-48
    80002426:	f406                	sd	ra,40(sp)
    80002428:	f022                	sd	s0,32(sp)
    8000242a:	ec26                	sd	s1,24(sp)
    8000242c:	e84a                	sd	s2,16(sp)
    8000242e:	e44e                	sd	s3,8(sp)
    80002430:	e052                	sd	s4,0(sp)
    80002432:	1800                	addi	s0,sp,48
    80002434:	84aa                	mv	s1,a0
    80002436:	8a2e                	mv	s4,a1
    80002438:	89b2                	mv	s3,a2
    8000243a:	8936                	mv	s2,a3
  struct proc *p = myproc();
    8000243c:	e0aff0ef          	jal	80001a46 <myproc>
  if(user_dst){
    80002440:	cc99                	beqz	s1,8000245e <either_copyout+0x3a>
    return copyout(p->pagetable, dst, src, len);
    80002442:	86ca                	mv	a3,s2
    80002444:	864e                	mv	a2,s3
    80002446:	85d2                	mv	a1,s4
    80002448:	6928                	ld	a0,80(a0)
    8000244a:	b66ff0ef          	jal	800017b0 <copyout>
  } else {
    memmove((char *)dst, src, len);
    return 0;
  }
}
    8000244e:	70a2                	ld	ra,40(sp)
    80002450:	7402                	ld	s0,32(sp)
    80002452:	64e2                	ld	s1,24(sp)
    80002454:	6942                	ld	s2,16(sp)
    80002456:	69a2                	ld	s3,8(sp)
    80002458:	6a02                	ld	s4,0(sp)
    8000245a:	6145                	addi	sp,sp,48
    8000245c:	8082                	ret
    memmove((char *)dst, src, len);
    8000245e:	0009061b          	sext.w	a2,s2
    80002462:	85ce                	mv	a1,s3
    80002464:	8552                	mv	a0,s4
    80002466:	8f3fe0ef          	jal	80000d58 <memmove>
    return 0;
    8000246a:	8526                	mv	a0,s1
    8000246c:	b7cd                	j	8000244e <either_copyout+0x2a>

000000008000246e <either_copyin>:
// Copy from either a user address, or kernel address,
// depending on usr_src.
// Returns 0 on success, -1 on error.
int
either_copyin(void *dst, int user_src, uint64 src, uint64 len)
{
    8000246e:	7179                	addi	sp,sp,-48
    80002470:	f406                	sd	ra,40(sp)
    80002472:	f022                	sd	s0,32(sp)
    80002474:	ec26                	sd	s1,24(sp)
    80002476:	e84a                	sd	s2,16(sp)
    80002478:	e44e                	sd	s3,8(sp)
    8000247a:	e052                	sd	s4,0(sp)
    8000247c:	1800                	addi	s0,sp,48
    8000247e:	8a2a                	mv	s4,a0
    80002480:	84ae                	mv	s1,a1
    80002482:	89b2                	mv	s3,a2
    80002484:	8936                	mv	s2,a3
  struct proc *p = myproc();
    80002486:	dc0ff0ef          	jal	80001a46 <myproc>
  if(user_src){
    8000248a:	cc99                	beqz	s1,800024a8 <either_copyin+0x3a>
    return copyin(p->pagetable, dst, src, len);
    8000248c:	86ca                	mv	a3,s2
    8000248e:	864e                	mv	a2,s3
    80002490:	85d2                	mv	a1,s4
    80002492:	6928                	ld	a0,80(a0)
    80002494:	bdaff0ef          	jal	8000186e <copyin>
  } else {
    memmove(dst, (char*)src, len);
    return 0;
  }
}
    80002498:	70a2                	ld	ra,40(sp)
    8000249a:	7402                	ld	s0,32(sp)
    8000249c:	64e2                	ld	s1,24(sp)
    8000249e:	6942                	ld	s2,16(sp)
    800024a0:	69a2                	ld	s3,8(sp)
    800024a2:	6a02                	ld	s4,0(sp)
    800024a4:	6145                	addi	sp,sp,48
    800024a6:	8082                	ret
    memmove(dst, (char*)src, len);
    800024a8:	0009061b          	sext.w	a2,s2
    800024ac:	85ce                	mv	a1,s3
    800024ae:	8552                	mv	a0,s4
    800024b0:	8a9fe0ef          	jal	80000d58 <memmove>
    return 0;
    800024b4:	8526                	mv	a0,s1
    800024b6:	b7cd                	j	80002498 <either_copyin+0x2a>

00000000800024b8 <procdump>:
// Print a process listing to console.  For debugging.
// Runs when user types ^P on console.
// No lock to avoid wedging a stuck machine further.
void
procdump(void)
{
    800024b8:	715d                	addi	sp,sp,-80
    800024ba:	e486                	sd	ra,72(sp)
    800024bc:	e0a2                	sd	s0,64(sp)
    800024be:	fc26                	sd	s1,56(sp)
    800024c0:	f84a                	sd	s2,48(sp)
    800024c2:	f44e                	sd	s3,40(sp)
    800024c4:	f052                	sd	s4,32(sp)
    800024c6:	ec56                	sd	s5,24(sp)
    800024c8:	e85a                	sd	s6,16(sp)
    800024ca:	e45e                	sd	s7,8(sp)
    800024cc:	0880                	addi	s0,sp,80
  [ZOMBIE]    "zombie"
  };
  struct proc *p;
  char *state;

  printf("\n");
    800024ce:	00005517          	auipc	a0,0x5
    800024d2:	baa50513          	addi	a0,a0,-1110 # 80007078 <etext+0x78>
    800024d6:	824fe0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    800024da:	0000e497          	auipc	s1,0xe
    800024de:	c7e48493          	addi	s1,s1,-898 # 80010158 <proc+0x3f0>
    800024e2:	0001e917          	auipc	s2,0x1e
    800024e6:	c7690913          	addi	s2,s2,-906 # 80020158 <bcache+0x3d8>
    if(p->state == UNUSED)
      continue;
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    800024ea:	4b15                	li	s6,5
      state = states[p->state];
    else
      state = "???";
    800024ec:	00005997          	auipc	s3,0x5
    800024f0:	d1498993          	addi	s3,s3,-748 # 80007200 <etext+0x200>
    printf("%d %s %s", p->pid, state, p->name);
    800024f4:	00005a97          	auipc	s5,0x5
    800024f8:	d14a8a93          	addi	s5,s5,-748 # 80007208 <etext+0x208>
    printf("\n");
    800024fc:	00005a17          	auipc	s4,0x5
    80002500:	b7ca0a13          	addi	s4,s4,-1156 # 80007078 <etext+0x78>
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002504:	00005b97          	auipc	s7,0x5
    80002508:	204b8b93          	addi	s7,s7,516 # 80007708 <states.0>
    8000250c:	a829                	j	80002526 <procdump+0x6e>
    printf("%d %s %s", p->pid, state, p->name);
    8000250e:	c406a583          	lw	a1,-960(a3)
    80002512:	8556                	mv	a0,s5
    80002514:	fe7fd0ef          	jal	800004fa <printf>
    printf("\n");
    80002518:	8552                	mv	a0,s4
    8000251a:	fe1fd0ef          	jal	800004fa <printf>
  for(p = proc; p < &proc[NPROC]; p++){
    8000251e:	40048493          	addi	s1,s1,1024
    80002522:	03248263          	beq	s1,s2,80002546 <procdump+0x8e>
    if(p->state == UNUSED)
    80002526:	86a6                	mv	a3,s1
    80002528:	c284a783          	lw	a5,-984(s1)
    8000252c:	dbed                	beqz	a5,8000251e <procdump+0x66>
      state = "???";
    8000252e:	864e                	mv	a2,s3
    if(p->state >= 0 && p->state < NELEM(states) && states[p->state])
    80002530:	fcfb6fe3          	bltu	s6,a5,8000250e <procdump+0x56>
    80002534:	02079713          	slli	a4,a5,0x20
    80002538:	01d75793          	srli	a5,a4,0x1d
    8000253c:	97de                	add	a5,a5,s7
    8000253e:	6390                	ld	a2,0(a5)
    80002540:	f679                	bnez	a2,8000250e <procdump+0x56>
      state = "???";
    80002542:	864e                	mv	a2,s3
    80002544:	b7e9                	j	8000250e <procdump+0x56>
  }
}
    80002546:	60a6                	ld	ra,72(sp)
    80002548:	6406                	ld	s0,64(sp)
    8000254a:	74e2                	ld	s1,56(sp)
    8000254c:	7942                	ld	s2,48(sp)
    8000254e:	79a2                	ld	s3,40(sp)
    80002550:	7a02                	ld	s4,32(sp)
    80002552:	6ae2                	ld	s5,24(sp)
    80002554:	6b42                	ld	s6,16(sp)
    80002556:	6ba2                	ld	s7,8(sp)
    80002558:	6161                	addi	sp,sp,80
    8000255a:	8082                	ret

000000008000255c <swtch>:
# Save current registers in old. Load from new.	


.globl swtch
swtch:
        sd ra, 0(a0)
    8000255c:	00153023          	sd	ra,0(a0)
        sd sp, 8(a0)
    80002560:	00253423          	sd	sp,8(a0)
        sd s0, 16(a0)
    80002564:	e900                	sd	s0,16(a0)
        sd s1, 24(a0)
    80002566:	ed04                	sd	s1,24(a0)
        sd s2, 32(a0)
    80002568:	03253023          	sd	s2,32(a0)
        sd s3, 40(a0)
    8000256c:	03353423          	sd	s3,40(a0)
        sd s4, 48(a0)
    80002570:	03453823          	sd	s4,48(a0)
        sd s5, 56(a0)
    80002574:	03553c23          	sd	s5,56(a0)
        sd s6, 64(a0)
    80002578:	05653023          	sd	s6,64(a0)
        sd s7, 72(a0)
    8000257c:	05753423          	sd	s7,72(a0)
        sd s8, 80(a0)
    80002580:	05853823          	sd	s8,80(a0)
        sd s9, 88(a0)
    80002584:	05953c23          	sd	s9,88(a0)
        sd s10, 96(a0)
    80002588:	07a53023          	sd	s10,96(a0)
        sd s11, 104(a0)
    8000258c:	07b53423          	sd	s11,104(a0)

        ld ra, 0(a1)
    80002590:	0005b083          	ld	ra,0(a1)
        ld sp, 8(a1)
    80002594:	0085b103          	ld	sp,8(a1)
        ld s0, 16(a1)
    80002598:	6980                	ld	s0,16(a1)
        ld s1, 24(a1)
    8000259a:	6d84                	ld	s1,24(a1)
        ld s2, 32(a1)
    8000259c:	0205b903          	ld	s2,32(a1)
        ld s3, 40(a1)
    800025a0:	0285b983          	ld	s3,40(a1)
        ld s4, 48(a1)
    800025a4:	0305ba03          	ld	s4,48(a1)
        ld s5, 56(a1)
    800025a8:	0385ba83          	ld	s5,56(a1)
        ld s6, 64(a1)
    800025ac:	0405bb03          	ld	s6,64(a1)
        ld s7, 72(a1)
    800025b0:	0485bb83          	ld	s7,72(a1)
        ld s8, 80(a1)
    800025b4:	0505bc03          	ld	s8,80(a1)
        ld s9, 88(a1)
    800025b8:	0585bc83          	ld	s9,88(a1)
        ld s10, 96(a1)
    800025bc:	0605bd03          	ld	s10,96(a1)
        ld s11, 104(a1)
    800025c0:	0685bd83          	ld	s11,104(a1)
        
        ret
    800025c4:	8082                	ret

00000000800025c6 <trapinit>:

extern int devintr();

void
trapinit(void)
{
    800025c6:	1141                	addi	sp,sp,-16
    800025c8:	e406                	sd	ra,8(sp)
    800025ca:	e022                	sd	s0,0(sp)
    800025cc:	0800                	addi	s0,sp,16
  initlock(&tickslock, "time");
    800025ce:	00005597          	auipc	a1,0x5
    800025d2:	c7a58593          	addi	a1,a1,-902 # 80007248 <etext+0x248>
    800025d6:	0001d517          	auipc	a0,0x1d
    800025da:	79250513          	addi	a0,a0,1938 # 8001fd68 <tickslock>
    800025de:	dc0fe0ef          	jal	80000b9e <initlock>
}
    800025e2:	60a2                	ld	ra,8(sp)
    800025e4:	6402                	ld	s0,0(sp)
    800025e6:	0141                	addi	sp,sp,16
    800025e8:	8082                	ret

00000000800025ea <trapinithart>:

// set up to take exceptions and traps while in the kernel.
void
trapinithart(void)
{
    800025ea:	1141                	addi	sp,sp,-16
    800025ec:	e406                	sd	ra,8(sp)
    800025ee:	e022                	sd	s0,0(sp)
    800025f0:	0800                	addi	s0,sp,16
  asm volatile("csrw stvec, %0" : : "r" (x));
    800025f2:	00003797          	auipc	a5,0x3
    800025f6:	f6e78793          	addi	a5,a5,-146 # 80005560 <kernelvec>
    800025fa:	10579073          	csrw	stvec,a5
  w_stvec((uint64)kernelvec);
}
    800025fe:	60a2                	ld	ra,8(sp)
    80002600:	6402                	ld	s0,0(sp)
    80002602:	0141                	addi	sp,sp,16
    80002604:	8082                	ret

0000000080002606 <prepare_return>:
//
// set up trapframe and control registers for a return to user space
//
void
prepare_return(void)
{
    80002606:	1141                	addi	sp,sp,-16
    80002608:	e406                	sd	ra,8(sp)
    8000260a:	e022                	sd	s0,0(sp)
    8000260c:	0800                	addi	s0,sp,16
  struct proc *p = myproc();
    8000260e:	c38ff0ef          	jal	80001a46 <myproc>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002612:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() & ~SSTATUS_SIE);
    80002616:	9bf5                	andi	a5,a5,-3
  asm volatile("csrw sstatus, %0" : : "r" (x));
    80002618:	10079073          	csrw	sstatus,a5
  // kerneltrap() to usertrap(). because a trap from kernel
  // code to usertrap would be a disaster, turn off interrupts.
  intr_off();

  // send syscalls, interrupts, and exceptions to uservec in trampoline.S
  uint64 trampoline_uservec = TRAMPOLINE + (uservec - trampoline);
    8000261c:	04000737          	lui	a4,0x4000
    80002620:	177d                	addi	a4,a4,-1 # 3ffffff <_entry-0x7c000001>
    80002622:	0732                	slli	a4,a4,0xc
    80002624:	00004797          	auipc	a5,0x4
    80002628:	9dc78793          	addi	a5,a5,-1572 # 80006000 <_trampoline>
    8000262c:	00004697          	auipc	a3,0x4
    80002630:	9d468693          	addi	a3,a3,-1580 # 80006000 <_trampoline>
    80002634:	8f95                	sub	a5,a5,a3
    80002636:	97ba                	add	a5,a5,a4
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002638:	10579073          	csrw	stvec,a5
  w_stvec(trampoline_uservec);

  // set up trapframe values that uservec will need when
  // the process next traps into the kernel.
  p->trapframe->kernel_satp = r_satp();         // kernel page table
    8000263c:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, satp" : "=r" (x) );
    8000263e:	18002773          	csrr	a4,satp
    80002642:	e398                	sd	a4,0(a5)
  p->trapframe->kernel_sp = p->kstack + PGSIZE; // process's kernel stack
    80002644:	6d38                	ld	a4,88(a0)
    80002646:	613c                	ld	a5,64(a0)
    80002648:	6685                	lui	a3,0x1
    8000264a:	97b6                	add	a5,a5,a3
    8000264c:	e71c                	sd	a5,8(a4)
  p->trapframe->kernel_trap = (uint64)usertrap;
    8000264e:	6d3c                	ld	a5,88(a0)
    80002650:	00000717          	auipc	a4,0x0
    80002654:	0fc70713          	addi	a4,a4,252 # 8000274c <usertrap>
    80002658:	eb98                	sd	a4,16(a5)
  p->trapframe->kernel_hartid = r_tp();         // hartid for cpuid()
    8000265a:	6d3c                	ld	a5,88(a0)
  asm volatile("mv %0, tp" : "=r" (x) );
    8000265c:	8712                	mv	a4,tp
    8000265e:	f398                	sd	a4,32(a5)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002660:	100027f3          	csrr	a5,sstatus
  // set up the registers that trampoline.S's sret will use
  // to get to user space.
  
  // set S Previous Privilege mode to User.
  unsigned long x = r_sstatus();
  x &= ~SSTATUS_SPP; // clear SPP to 0 for user mode
    80002664:	eff7f793          	andi	a5,a5,-257
  x |= SSTATUS_SPIE; // enable interrupts in user mode
    80002668:	0207e793          	ori	a5,a5,32
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000266c:	10079073          	csrw	sstatus,a5
  w_sstatus(x);

  // set S Exception Program Counter to the saved user pc.
  w_sepc(p->trapframe->epc);
    80002670:	6d3c                	ld	a5,88(a0)
  asm volatile("csrw sepc, %0" : : "r" (x));
    80002672:	6f9c                	ld	a5,24(a5)
    80002674:	14179073          	csrw	sepc,a5
}
    80002678:	60a2                	ld	ra,8(sp)
    8000267a:	6402                	ld	s0,0(sp)
    8000267c:	0141                	addi	sp,sp,16
    8000267e:	8082                	ret

0000000080002680 <clockintr>:
  w_sstatus(sstatus);
}

void
clockintr()
{
    80002680:	1141                	addi	sp,sp,-16
    80002682:	e406                	sd	ra,8(sp)
    80002684:	e022                	sd	s0,0(sp)
    80002686:	0800                	addi	s0,sp,16
  if(cpuid() == 0){
    80002688:	b8aff0ef          	jal	80001a12 <cpuid>
    8000268c:	cd11                	beqz	a0,800026a8 <clockintr+0x28>
  asm volatile("csrr %0, time" : "=r" (x) );
    8000268e:	c01027f3          	rdtime	a5
  }

  // ask for the next timer interrupt. this also clears
  // the interrupt request. 1000000 is about a tenth
  // of a second.
  w_stimecmp(r_time() + 1000000);
    80002692:	000f4737          	lui	a4,0xf4
    80002696:	24070713          	addi	a4,a4,576 # f4240 <_entry-0x7ff0bdc0>
    8000269a:	97ba                	add	a5,a5,a4
  asm volatile("csrw 0x14d, %0" : : "r" (x));
    8000269c:	14d79073          	csrw	stimecmp,a5
}
    800026a0:	60a2                	ld	ra,8(sp)
    800026a2:	6402                	ld	s0,0(sp)
    800026a4:	0141                	addi	sp,sp,16
    800026a6:	8082                	ret
    acquire(&tickslock);
    800026a8:	0001d517          	auipc	a0,0x1d
    800026ac:	6c050513          	addi	a0,a0,1728 # 8001fd68 <tickslock>
    800026b0:	d78fe0ef          	jal	80000c28 <acquire>
    ticks++;
    800026b4:	00005717          	auipc	a4,0x5
    800026b8:	18470713          	addi	a4,a4,388 # 80007838 <ticks>
    800026bc:	431c                	lw	a5,0(a4)
    800026be:	2785                	addiw	a5,a5,1
    800026c0:	c31c                	sw	a5,0(a4)
    wakeup(&ticks);
    800026c2:	853a                	mv	a0,a4
    800026c4:	a53ff0ef          	jal	80002116 <wakeup>
    release(&tickslock);
    800026c8:	0001d517          	auipc	a0,0x1d
    800026cc:	6a050513          	addi	a0,a0,1696 # 8001fd68 <tickslock>
    800026d0:	decfe0ef          	jal	80000cbc <release>
    800026d4:	bf6d                	j	8000268e <clockintr+0xe>

00000000800026d6 <devintr>:
// returns 2 if timer interrupt,
// 1 if other device,
// 0 if not recognized.
int
devintr()
{
    800026d6:	1101                	addi	sp,sp,-32
    800026d8:	ec06                	sd	ra,24(sp)
    800026da:	e822                	sd	s0,16(sp)
    800026dc:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, scause" : "=r" (x) );
    800026de:	14202773          	csrr	a4,scause
  uint64 scause = r_scause();

  if(scause == 0x8000000000000009L){
    800026e2:	57fd                	li	a5,-1
    800026e4:	17fe                	slli	a5,a5,0x3f
    800026e6:	07a5                	addi	a5,a5,9
    800026e8:	00f70c63          	beq	a4,a5,80002700 <devintr+0x2a>
    // now allowed to interrupt again.
    if(irq)
      plic_complete(irq);

    return 1;
  } else if(scause == 0x8000000000000005L){
    800026ec:	57fd                	li	a5,-1
    800026ee:	17fe                	slli	a5,a5,0x3f
    800026f0:	0795                	addi	a5,a5,5
    // timer interrupt.
    clockintr();
    return 2;
  } else {
    return 0;
    800026f2:	4501                	li	a0,0
  } else if(scause == 0x8000000000000005L){
    800026f4:	04f70863          	beq	a4,a5,80002744 <devintr+0x6e>
  }
}
    800026f8:	60e2                	ld	ra,24(sp)
    800026fa:	6442                	ld	s0,16(sp)
    800026fc:	6105                	addi	sp,sp,32
    800026fe:	8082                	ret
    80002700:	e426                	sd	s1,8(sp)
    int irq = plic_claim();
    80002702:	70b020ef          	jal	8000560c <plic_claim>
    80002706:	872a                	mv	a4,a0
    80002708:	84aa                	mv	s1,a0
    if(irq == UART0_IRQ){
    8000270a:	47a9                	li	a5,10
    8000270c:	00f50963          	beq	a0,a5,8000271e <devintr+0x48>
    } else if(irq == VIRTIO0_IRQ){
    80002710:	4785                	li	a5,1
    80002712:	00f50963          	beq	a0,a5,80002724 <devintr+0x4e>
    return 1;
    80002716:	4505                	li	a0,1
    } else if(irq){
    80002718:	eb09                	bnez	a4,8000272a <devintr+0x54>
    8000271a:	64a2                	ld	s1,8(sp)
    8000271c:	bff1                	j	800026f8 <devintr+0x22>
      uartintr();
    8000271e:	ad6fe0ef          	jal	800009f4 <uartintr>
    if(irq)
    80002722:	a819                	j	80002738 <devintr+0x62>
      virtio_disk_intr();
    80002724:	37e030ef          	jal	80005aa2 <virtio_disk_intr>
    if(irq)
    80002728:	a801                	j	80002738 <devintr+0x62>
      printf("unexpected interrupt irq=%d\n", irq);
    8000272a:	85ba                	mv	a1,a4
    8000272c:	00005517          	auipc	a0,0x5
    80002730:	b2450513          	addi	a0,a0,-1244 # 80007250 <etext+0x250>
    80002734:	dc7fd0ef          	jal	800004fa <printf>
      plic_complete(irq);
    80002738:	8526                	mv	a0,s1
    8000273a:	6f3020ef          	jal	8000562c <plic_complete>
    return 1;
    8000273e:	4505                	li	a0,1
    80002740:	64a2                	ld	s1,8(sp)
    80002742:	bf5d                	j	800026f8 <devintr+0x22>
    clockintr();
    80002744:	f3dff0ef          	jal	80002680 <clockintr>
    return 2;
    80002748:	4509                	li	a0,2
    8000274a:	b77d                	j	800026f8 <devintr+0x22>

000000008000274c <usertrap>:
{
    8000274c:	1101                	addi	sp,sp,-32
    8000274e:	ec06                	sd	ra,24(sp)
    80002750:	e822                	sd	s0,16(sp)
    80002752:	e426                	sd	s1,8(sp)
    80002754:	e04a                	sd	s2,0(sp)
    80002756:	1000                	addi	s0,sp,32
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002758:	100027f3          	csrr	a5,sstatus
  if((r_sstatus() & SSTATUS_SPP) != 0)
    8000275c:	1007f793          	andi	a5,a5,256
    80002760:	efad                	bnez	a5,800027da <usertrap+0x8e>
  asm volatile("csrw stvec, %0" : : "r" (x));
    80002762:	00003797          	auipc	a5,0x3
    80002766:	dfe78793          	addi	a5,a5,-514 # 80005560 <kernelvec>
    8000276a:	10579073          	csrw	stvec,a5
  struct proc *p = myproc();
    8000276e:	ad8ff0ef          	jal	80001a46 <myproc>
    80002772:	84aa                	mv	s1,a0
  p->trapframe->epc = r_sepc();
    80002774:	6d3c                	ld	a5,88(a0)
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002776:	14102773          	csrr	a4,sepc
    8000277a:	ef98                	sd	a4,24(a5)
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000277c:	14202773          	csrr	a4,scause
  if(r_scause() == 8){
    80002780:	47a1                	li	a5,8
    80002782:	06f70263          	beq	a4,a5,800027e6 <usertrap+0x9a>
  } else if((which_dev = devintr()) != 0){
    80002786:	f51ff0ef          	jal	800026d6 <devintr>
    8000278a:	892a                	mv	s2,a0
    8000278c:	ed4d                	bnez	a0,80002846 <usertrap+0xfa>
    8000278e:	14202773          	csrr	a4,scause
  } else if((r_scause() == 15 || r_scause() == 13 || r_scause() == 12) &&
    80002792:	47bd                	li	a5,15
    80002794:	08f70d63          	beq	a4,a5,8000282e <usertrap+0xe2>
    80002798:	14202773          	csrr	a4,scause
    8000279c:	47b5                	li	a5,13
    8000279e:	08f70863          	beq	a4,a5,8000282e <usertrap+0xe2>
    800027a2:	14202773          	csrr	a4,scause
    800027a6:	47b1                	li	a5,12
    800027a8:	08f70363          	beq	a4,a5,8000282e <usertrap+0xe2>
    800027ac:	142025f3          	csrr	a1,scause
    printf("usertrap(): unexpected scause 0x%lx pid=%d\n", r_scause(), p->pid);
    800027b0:	5890                	lw	a2,48(s1)
    800027b2:	00005517          	auipc	a0,0x5
    800027b6:	ade50513          	addi	a0,a0,-1314 # 80007290 <etext+0x290>
    800027ba:	d41fd0ef          	jal	800004fa <printf>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800027be:	141025f3          	csrr	a1,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800027c2:	14302673          	csrr	a2,stval
    printf("            sepc=0x%lx stval=0x%lx\n", r_sepc(), r_stval());
    800027c6:	00005517          	auipc	a0,0x5
    800027ca:	afa50513          	addi	a0,a0,-1286 # 800072c0 <etext+0x2c0>
    800027ce:	d2dfd0ef          	jal	800004fa <printf>
    setkilled(p);
    800027d2:	8526                	mv	a0,s1
    800027d4:	b0fff0ef          	jal	800022e2 <setkilled>
    800027d8:	a035                	j	80002804 <usertrap+0xb8>
    panic("usertrap: not from user mode");
    800027da:	00005517          	auipc	a0,0x5
    800027de:	a9650513          	addi	a0,a0,-1386 # 80007270 <etext+0x270>
    800027e2:	842fe0ef          	jal	80000824 <panic>
    if(killed(p))
    800027e6:	b21ff0ef          	jal	80002306 <killed>
    800027ea:	ed15                	bnez	a0,80002826 <usertrap+0xda>
    p->trapframe->epc += 4;
    800027ec:	6cb8                	ld	a4,88(s1)
    800027ee:	6f1c                	ld	a5,24(a4)
    800027f0:	0791                	addi	a5,a5,4
    800027f2:	ef1c                	sd	a5,24(a4)
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    800027f4:	100027f3          	csrr	a5,sstatus
  w_sstatus(r_sstatus() | SSTATUS_SIE);
    800027f8:	0027e793          	ori	a5,a5,2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    800027fc:	10079073          	csrw	sstatus,a5
    syscall();
    80002800:	240000ef          	jal	80002a40 <syscall>
  if(killed(p))
    80002804:	8526                	mv	a0,s1
    80002806:	b01ff0ef          	jal	80002306 <killed>
    8000280a:	e139                	bnez	a0,80002850 <usertrap+0x104>
  prepare_return();
    8000280c:	dfbff0ef          	jal	80002606 <prepare_return>
  uint64 satp = MAKE_SATP(p->pagetable);
    80002810:	68a8                	ld	a0,80(s1)
    80002812:	8131                	srli	a0,a0,0xc
    80002814:	57fd                	li	a5,-1
    80002816:	17fe                	slli	a5,a5,0x3f
    80002818:	8d5d                	or	a0,a0,a5
}
    8000281a:	60e2                	ld	ra,24(sp)
    8000281c:	6442                	ld	s0,16(sp)
    8000281e:	64a2                	ld	s1,8(sp)
    80002820:	6902                	ld	s2,0(sp)
    80002822:	6105                	addi	sp,sp,32
    80002824:	8082                	ret
      kexit(-1);
    80002826:	557d                	li	a0,-1
    80002828:	9afff0ef          	jal	800021d6 <kexit>
    8000282c:	b7c1                	j	800027ec <usertrap+0xa0>
  asm volatile("csrr %0, stval" : "=r" (x) );
    8000282e:	143025f3          	csrr	a1,stval
  asm volatile("csrr %0, scause" : "=r" (x) );
    80002832:	14202673          	csrr	a2,scause
            vmfault(p->pagetable, r_stval(), (r_scause() == 13)? 1 : 0) != 0) {
    80002836:	164d                	addi	a2,a2,-13 # ff3 <_entry-0x7ffff00d>
    80002838:	00163613          	seqz	a2,a2
    8000283c:	68a8                	ld	a0,80(s1)
    8000283e:	d93fe0ef          	jal	800015d0 <vmfault>
  } else if((r_scause() == 15 || r_scause() == 13 || r_scause() == 12) &&
    80002842:	f169                	bnez	a0,80002804 <usertrap+0xb8>
    80002844:	b7a5                	j	800027ac <usertrap+0x60>
  if(killed(p))
    80002846:	8526                	mv	a0,s1
    80002848:	abfff0ef          	jal	80002306 <killed>
    8000284c:	c511                	beqz	a0,80002858 <usertrap+0x10c>
    8000284e:	a011                	j	80002852 <usertrap+0x106>
    80002850:	4901                	li	s2,0
    kexit(-1);
    80002852:	557d                	li	a0,-1
    80002854:	983ff0ef          	jal	800021d6 <kexit>
  if(which_dev == 2)
    80002858:	4789                	li	a5,2
    8000285a:	faf919e3          	bne	s2,a5,8000280c <usertrap+0xc0>
    yield();
    8000285e:	841ff0ef          	jal	8000209e <yield>
    80002862:	b76d                	j	8000280c <usertrap+0xc0>

0000000080002864 <kerneltrap>:
{
    80002864:	7179                	addi	sp,sp,-48
    80002866:	f406                	sd	ra,40(sp)
    80002868:	f022                	sd	s0,32(sp)
    8000286a:	ec26                	sd	s1,24(sp)
    8000286c:	e84a                	sd	s2,16(sp)
    8000286e:	e44e                	sd	s3,8(sp)
    80002870:	1800                	addi	s0,sp,48
  asm volatile("csrr %0, sepc" : "=r" (x) );
    80002872:	14102973          	csrr	s2,sepc
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002876:	100024f3          	csrr	s1,sstatus
  asm volatile("csrr %0, scause" : "=r" (x) );
    8000287a:	142027f3          	csrr	a5,scause
    8000287e:	89be                	mv	s3,a5
  if((sstatus & SSTATUS_SPP) == 0)
    80002880:	1004f793          	andi	a5,s1,256
    80002884:	c795                	beqz	a5,800028b0 <kerneltrap+0x4c>
  asm volatile("csrr %0, sstatus" : "=r" (x) );
    80002886:	100027f3          	csrr	a5,sstatus
  return (x & SSTATUS_SIE) != 0;
    8000288a:	8b89                	andi	a5,a5,2
  if(intr_get() != 0)
    8000288c:	eb85                	bnez	a5,800028bc <kerneltrap+0x58>
  if((which_dev = devintr()) == 0){
    8000288e:	e49ff0ef          	jal	800026d6 <devintr>
    80002892:	c91d                	beqz	a0,800028c8 <kerneltrap+0x64>
  if(which_dev == 2 && myproc() != 0)
    80002894:	4789                	li	a5,2
    80002896:	04f50a63          	beq	a0,a5,800028ea <kerneltrap+0x86>
  asm volatile("csrw sepc, %0" : : "r" (x));
    8000289a:	14191073          	csrw	sepc,s2
  asm volatile("csrw sstatus, %0" : : "r" (x));
    8000289e:	10049073          	csrw	sstatus,s1
}
    800028a2:	70a2                	ld	ra,40(sp)
    800028a4:	7402                	ld	s0,32(sp)
    800028a6:	64e2                	ld	s1,24(sp)
    800028a8:	6942                	ld	s2,16(sp)
    800028aa:	69a2                	ld	s3,8(sp)
    800028ac:	6145                	addi	sp,sp,48
    800028ae:	8082                	ret
    panic("kerneltrap: not from supervisor mode");
    800028b0:	00005517          	auipc	a0,0x5
    800028b4:	a3850513          	addi	a0,a0,-1480 # 800072e8 <etext+0x2e8>
    800028b8:	f6dfd0ef          	jal	80000824 <panic>
    panic("kerneltrap: interrupts enabled");
    800028bc:	00005517          	auipc	a0,0x5
    800028c0:	a5450513          	addi	a0,a0,-1452 # 80007310 <etext+0x310>
    800028c4:	f61fd0ef          	jal	80000824 <panic>
  asm volatile("csrr %0, sepc" : "=r" (x) );
    800028c8:	14102673          	csrr	a2,sepc
  asm volatile("csrr %0, stval" : "=r" (x) );
    800028cc:	143026f3          	csrr	a3,stval
    printf("scause=0x%lx sepc=0x%lx stval=0x%lx\n", scause, r_sepc(), r_stval());
    800028d0:	85ce                	mv	a1,s3
    800028d2:	00005517          	auipc	a0,0x5
    800028d6:	a5e50513          	addi	a0,a0,-1442 # 80007330 <etext+0x330>
    800028da:	c21fd0ef          	jal	800004fa <printf>
    panic("kerneltrap");
    800028de:	00005517          	auipc	a0,0x5
    800028e2:	a7a50513          	addi	a0,a0,-1414 # 80007358 <etext+0x358>
    800028e6:	f3ffd0ef          	jal	80000824 <panic>
  if(which_dev == 2 && myproc() != 0)
    800028ea:	95cff0ef          	jal	80001a46 <myproc>
    800028ee:	d555                	beqz	a0,8000289a <kerneltrap+0x36>
    yield();
    800028f0:	faeff0ef          	jal	8000209e <yield>
    800028f4:	b75d                	j	8000289a <kerneltrap+0x36>

00000000800028f6 <argraw>:
  return strlen(buf);
}

static uint64
argraw(int n)
{
    800028f6:	1101                	addi	sp,sp,-32
    800028f8:	ec06                	sd	ra,24(sp)
    800028fa:	e822                	sd	s0,16(sp)
    800028fc:	e426                	sd	s1,8(sp)
    800028fe:	1000                	addi	s0,sp,32
    80002900:	84aa                	mv	s1,a0
  struct proc *p = myproc();
    80002902:	944ff0ef          	jal	80001a46 <myproc>
  switch (n) {
    80002906:	4795                	li	a5,5
    80002908:	0497e163          	bltu	a5,s1,8000294a <argraw+0x54>
    8000290c:	048a                	slli	s1,s1,0x2
    8000290e:	00005717          	auipc	a4,0x5
    80002912:	e2a70713          	addi	a4,a4,-470 # 80007738 <states.0+0x30>
    80002916:	94ba                	add	s1,s1,a4
    80002918:	409c                	lw	a5,0(s1)
    8000291a:	97ba                	add	a5,a5,a4
    8000291c:	8782                	jr	a5
  case 0:
    return p->trapframe->a0;
    8000291e:	6d3c                	ld	a5,88(a0)
    80002920:	7ba8                	ld	a0,112(a5)
  case 5:
    return p->trapframe->a5;
  }
  panic("argraw");
  return -1;
}
    80002922:	60e2                	ld	ra,24(sp)
    80002924:	6442                	ld	s0,16(sp)
    80002926:	64a2                	ld	s1,8(sp)
    80002928:	6105                	addi	sp,sp,32
    8000292a:	8082                	ret
    return p->trapframe->a1;
    8000292c:	6d3c                	ld	a5,88(a0)
    8000292e:	7fa8                	ld	a0,120(a5)
    80002930:	bfcd                	j	80002922 <argraw+0x2c>
    return p->trapframe->a2;
    80002932:	6d3c                	ld	a5,88(a0)
    80002934:	63c8                	ld	a0,128(a5)
    80002936:	b7f5                	j	80002922 <argraw+0x2c>
    return p->trapframe->a3;
    80002938:	6d3c                	ld	a5,88(a0)
    8000293a:	67c8                	ld	a0,136(a5)
    8000293c:	b7dd                	j	80002922 <argraw+0x2c>
    return p->trapframe->a4;
    8000293e:	6d3c                	ld	a5,88(a0)
    80002940:	6bc8                	ld	a0,144(a5)
    80002942:	b7c5                	j	80002922 <argraw+0x2c>
    return p->trapframe->a5;
    80002944:	6d3c                	ld	a5,88(a0)
    80002946:	6fc8                	ld	a0,152(a5)
    80002948:	bfe9                	j	80002922 <argraw+0x2c>
  panic("argraw");
    8000294a:	00005517          	auipc	a0,0x5
    8000294e:	a1e50513          	addi	a0,a0,-1506 # 80007368 <etext+0x368>
    80002952:	ed3fd0ef          	jal	80000824 <panic>

0000000080002956 <fetchaddr>:
{
    80002956:	1101                	addi	sp,sp,-32
    80002958:	ec06                	sd	ra,24(sp)
    8000295a:	e822                	sd	s0,16(sp)
    8000295c:	e426                	sd	s1,8(sp)
    8000295e:	e04a                	sd	s2,0(sp)
    80002960:	1000                	addi	s0,sp,32
    80002962:	84aa                	mv	s1,a0
    80002964:	892e                	mv	s2,a1
  struct proc *p = myproc();
    80002966:	8e0ff0ef          	jal	80001a46 <myproc>
  if(addr >= p->sz || addr+sizeof(uint64) > p->sz) // both tests needed, in case of overflow
    8000296a:	653c                	ld	a5,72(a0)
    8000296c:	02f4f663          	bgeu	s1,a5,80002998 <fetchaddr+0x42>
    80002970:	00848713          	addi	a4,s1,8
    80002974:	02e7e463          	bltu	a5,a4,8000299c <fetchaddr+0x46>
  if(copyin(p->pagetable, (char *)ip, addr, sizeof(*ip)) != 0)
    80002978:	46a1                	li	a3,8
    8000297a:	8626                	mv	a2,s1
    8000297c:	85ca                	mv	a1,s2
    8000297e:	6928                	ld	a0,80(a0)
    80002980:	eeffe0ef          	jal	8000186e <copyin>
    80002984:	00a03533          	snez	a0,a0
    80002988:	40a0053b          	negw	a0,a0
}
    8000298c:	60e2                	ld	ra,24(sp)
    8000298e:	6442                	ld	s0,16(sp)
    80002990:	64a2                	ld	s1,8(sp)
    80002992:	6902                	ld	s2,0(sp)
    80002994:	6105                	addi	sp,sp,32
    80002996:	8082                	ret
    return -1;
    80002998:	557d                	li	a0,-1
    8000299a:	bfcd                	j	8000298c <fetchaddr+0x36>
    8000299c:	557d                	li	a0,-1
    8000299e:	b7fd                	j	8000298c <fetchaddr+0x36>

00000000800029a0 <fetchstr>:
{
    800029a0:	7179                	addi	sp,sp,-48
    800029a2:	f406                	sd	ra,40(sp)
    800029a4:	f022                	sd	s0,32(sp)
    800029a6:	ec26                	sd	s1,24(sp)
    800029a8:	e84a                	sd	s2,16(sp)
    800029aa:	e44e                	sd	s3,8(sp)
    800029ac:	1800                	addi	s0,sp,48
    800029ae:	89aa                	mv	s3,a0
    800029b0:	84ae                	mv	s1,a1
    800029b2:	8932                	mv	s2,a2
  struct proc *p = myproc();
    800029b4:	892ff0ef          	jal	80001a46 <myproc>
  if(copyinstr(p->pagetable, buf, addr, max) < 0)
    800029b8:	86ca                	mv	a3,s2
    800029ba:	864e                	mv	a2,s3
    800029bc:	85a6                	mv	a1,s1
    800029be:	6928                	ld	a0,80(a0)
    800029c0:	b39fe0ef          	jal	800014f8 <copyinstr>
    800029c4:	00054c63          	bltz	a0,800029dc <fetchstr+0x3c>
  return strlen(buf);
    800029c8:	8526                	mv	a0,s1
    800029ca:	cb8fe0ef          	jal	80000e82 <strlen>
}
    800029ce:	70a2                	ld	ra,40(sp)
    800029d0:	7402                	ld	s0,32(sp)
    800029d2:	64e2                	ld	s1,24(sp)
    800029d4:	6942                	ld	s2,16(sp)
    800029d6:	69a2                	ld	s3,8(sp)
    800029d8:	6145                	addi	sp,sp,48
    800029da:	8082                	ret
    return -1;
    800029dc:	557d                	li	a0,-1
    800029de:	bfc5                	j	800029ce <fetchstr+0x2e>

00000000800029e0 <argint>:

// Fetch the nth 32-bit system call argument.
void
argint(int n, int *ip)
{
    800029e0:	1101                	addi	sp,sp,-32
    800029e2:	ec06                	sd	ra,24(sp)
    800029e4:	e822                	sd	s0,16(sp)
    800029e6:	e426                	sd	s1,8(sp)
    800029e8:	1000                	addi	s0,sp,32
    800029ea:	84ae                	mv	s1,a1
  *ip = argraw(n);
    800029ec:	f0bff0ef          	jal	800028f6 <argraw>
    800029f0:	c088                	sw	a0,0(s1)
}
    800029f2:	60e2                	ld	ra,24(sp)
    800029f4:	6442                	ld	s0,16(sp)
    800029f6:	64a2                	ld	s1,8(sp)
    800029f8:	6105                	addi	sp,sp,32
    800029fa:	8082                	ret

00000000800029fc <argaddr>:
// Retrieve an argument as a pointer.
// Doesn't check for legality, since
// copyin/copyout will do that.
void
argaddr(int n, uint64 *ip)
{
    800029fc:	1101                	addi	sp,sp,-32
    800029fe:	ec06                	sd	ra,24(sp)
    80002a00:	e822                	sd	s0,16(sp)
    80002a02:	e426                	sd	s1,8(sp)
    80002a04:	1000                	addi	s0,sp,32
    80002a06:	84ae                	mv	s1,a1
  *ip = argraw(n);
    80002a08:	eefff0ef          	jal	800028f6 <argraw>
    80002a0c:	e088                	sd	a0,0(s1)
}
    80002a0e:	60e2                	ld	ra,24(sp)
    80002a10:	6442                	ld	s0,16(sp)
    80002a12:	64a2                	ld	s1,8(sp)
    80002a14:	6105                	addi	sp,sp,32
    80002a16:	8082                	ret

0000000080002a18 <argstr>:
// Fetch the nth word-sized system call argument as a null-terminated string.
// Copies into buf, at most max.
// Returns string length if OK (including nul), -1 if error.
int
argstr(int n, char *buf, int max)
{
    80002a18:	1101                	addi	sp,sp,-32
    80002a1a:	ec06                	sd	ra,24(sp)
    80002a1c:	e822                	sd	s0,16(sp)
    80002a1e:	e426                	sd	s1,8(sp)
    80002a20:	e04a                	sd	s2,0(sp)
    80002a22:	1000                	addi	s0,sp,32
    80002a24:	892e                	mv	s2,a1
    80002a26:	84b2                	mv	s1,a2
  *ip = argraw(n);
    80002a28:	ecfff0ef          	jal	800028f6 <argraw>
  uint64 addr;
  argaddr(n, &addr);
  return fetchstr(addr, buf, max);
    80002a2c:	8626                	mv	a2,s1
    80002a2e:	85ca                	mv	a1,s2
    80002a30:	f71ff0ef          	jal	800029a0 <fetchstr>
}
    80002a34:	60e2                	ld	ra,24(sp)
    80002a36:	6442                	ld	s0,16(sp)
    80002a38:	64a2                	ld	s1,8(sp)
    80002a3a:	6902                	ld	s2,0(sp)
    80002a3c:	6105                	addi	sp,sp,32
    80002a3e:	8082                	ret

0000000080002a40 <syscall>:
[SYS_close]   sys_close,
};

void
syscall(void)
{
    80002a40:	1101                	addi	sp,sp,-32
    80002a42:	ec06                	sd	ra,24(sp)
    80002a44:	e822                	sd	s0,16(sp)
    80002a46:	e426                	sd	s1,8(sp)
    80002a48:	e04a                	sd	s2,0(sp)
    80002a4a:	1000                	addi	s0,sp,32
  int num;
  struct proc *p = myproc();
    80002a4c:	ffbfe0ef          	jal	80001a46 <myproc>
    80002a50:	84aa                	mv	s1,a0

  num = p->trapframe->a7;
    80002a52:	05853903          	ld	s2,88(a0)
    80002a56:	0a893783          	ld	a5,168(s2)
    80002a5a:	0007869b          	sext.w	a3,a5
  if(num > 0 && num < NELEM(syscalls) && syscalls[num]) {
    80002a5e:	37fd                	addiw	a5,a5,-1
    80002a60:	4751                	li	a4,20
    80002a62:	00f76f63          	bltu	a4,a5,80002a80 <syscall+0x40>
    80002a66:	00369713          	slli	a4,a3,0x3
    80002a6a:	00005797          	auipc	a5,0x5
    80002a6e:	ce678793          	addi	a5,a5,-794 # 80007750 <syscalls>
    80002a72:	97ba                	add	a5,a5,a4
    80002a74:	639c                	ld	a5,0(a5)
    80002a76:	c789                	beqz	a5,80002a80 <syscall+0x40>
    // Use num to lookup the system call function for num, call it,
    // and store its return value in p->trapframe->a0
    p->trapframe->a0 = syscalls[num]();
    80002a78:	9782                	jalr	a5
    80002a7a:	06a93823          	sd	a0,112(s2)
    80002a7e:	a829                	j	80002a98 <syscall+0x58>
  } else {
    printf("%d %s: unknown sys call %d\n",
    80002a80:	3f048613          	addi	a2,s1,1008
    80002a84:	588c                	lw	a1,48(s1)
    80002a86:	00005517          	auipc	a0,0x5
    80002a8a:	8ea50513          	addi	a0,a0,-1814 # 80007370 <etext+0x370>
    80002a8e:	a6dfd0ef          	jal	800004fa <printf>
            p->pid, p->name, num);
    p->trapframe->a0 = -1;
    80002a92:	6cbc                	ld	a5,88(s1)
    80002a94:	577d                	li	a4,-1
    80002a96:	fbb8                	sd	a4,112(a5)
  }
}
    80002a98:	60e2                	ld	ra,24(sp)
    80002a9a:	6442                	ld	s0,16(sp)
    80002a9c:	64a2                	ld	s1,8(sp)
    80002a9e:	6902                	ld	s2,0(sp)
    80002aa0:	6105                	addi	sp,sp,32
    80002aa2:	8082                	ret

0000000080002aa4 <sys_exit>:
#include "proc.h"
#include "vm.h"

uint64
sys_exit(void)
{
    80002aa4:	1101                	addi	sp,sp,-32
    80002aa6:	ec06                	sd	ra,24(sp)
    80002aa8:	e822                	sd	s0,16(sp)
    80002aaa:	1000                	addi	s0,sp,32
  int n;
  argint(0, &n);
    80002aac:	fec40593          	addi	a1,s0,-20
    80002ab0:	4501                	li	a0,0
    80002ab2:	f2fff0ef          	jal	800029e0 <argint>
  kexit(n);
    80002ab6:	fec42503          	lw	a0,-20(s0)
    80002aba:	f1cff0ef          	jal	800021d6 <kexit>
  return 0;  // not reached
}
    80002abe:	4501                	li	a0,0
    80002ac0:	60e2                	ld	ra,24(sp)
    80002ac2:	6442                	ld	s0,16(sp)
    80002ac4:	6105                	addi	sp,sp,32
    80002ac6:	8082                	ret

0000000080002ac8 <sys_getpid>:

uint64
sys_getpid(void)
{
    80002ac8:	1141                	addi	sp,sp,-16
    80002aca:	e406                	sd	ra,8(sp)
    80002acc:	e022                	sd	s0,0(sp)
    80002ace:	0800                	addi	s0,sp,16
  return myproc()->pid;
    80002ad0:	f77fe0ef          	jal	80001a46 <myproc>
}
    80002ad4:	5908                	lw	a0,48(a0)
    80002ad6:	60a2                	ld	ra,8(sp)
    80002ad8:	6402                	ld	s0,0(sp)
    80002ada:	0141                	addi	sp,sp,16
    80002adc:	8082                	ret

0000000080002ade <sys_fork>:

uint64
sys_fork(void)
{
    80002ade:	1141                	addi	sp,sp,-16
    80002ae0:	e406                	sd	ra,8(sp)
    80002ae2:	e022                	sd	s0,0(sp)
    80002ae4:	0800                	addi	s0,sp,16
  return kfork();
    80002ae6:	ae2ff0ef          	jal	80001dc8 <kfork>
}
    80002aea:	60a2                	ld	ra,8(sp)
    80002aec:	6402                	ld	s0,0(sp)
    80002aee:	0141                	addi	sp,sp,16
    80002af0:	8082                	ret

0000000080002af2 <sys_wait>:

uint64
sys_wait(void)
{
    80002af2:	1101                	addi	sp,sp,-32
    80002af4:	ec06                	sd	ra,24(sp)
    80002af6:	e822                	sd	s0,16(sp)
    80002af8:	1000                	addi	s0,sp,32
  uint64 p;
  argaddr(0, &p);
    80002afa:	fe840593          	addi	a1,s0,-24
    80002afe:	4501                	li	a0,0
    80002b00:	efdff0ef          	jal	800029fc <argaddr>
  return kwait(p);
    80002b04:	fe843503          	ld	a0,-24(s0)
    80002b08:	829ff0ef          	jal	80002330 <kwait>
}
    80002b0c:	60e2                	ld	ra,24(sp)
    80002b0e:	6442                	ld	s0,16(sp)
    80002b10:	6105                	addi	sp,sp,32
    80002b12:	8082                	ret

0000000080002b14 <sys_sbrk>:

uint64
sys_sbrk(void)
{
    80002b14:	7179                	addi	sp,sp,-48
    80002b16:	f406                	sd	ra,40(sp)
    80002b18:	f022                	sd	s0,32(sp)
    80002b1a:	ec26                	sd	s1,24(sp)
    80002b1c:	1800                	addi	s0,sp,48
  uint64 addr;
  int t;
  int n;

  argint(0, &n);
    80002b1e:	fd840593          	addi	a1,s0,-40
    80002b22:	4501                	li	a0,0
    80002b24:	ebdff0ef          	jal	800029e0 <argint>
  argint(1, &t);
    80002b28:	fdc40593          	addi	a1,s0,-36
    80002b2c:	4505                	li	a0,1
    80002b2e:	eb3ff0ef          	jal	800029e0 <argint>
  addr = myproc()->sz;
    80002b32:	f15fe0ef          	jal	80001a46 <myproc>
    80002b36:	6524                	ld	s1,72(a0)

  if(t == SBRK_EAGER || n < 0) {
    80002b38:	fdc42703          	lw	a4,-36(s0)
    80002b3c:	4785                	li	a5,1
    80002b3e:	02f70763          	beq	a4,a5,80002b6c <sys_sbrk+0x58>
    80002b42:	fd842783          	lw	a5,-40(s0)
    80002b46:	0207c363          	bltz	a5,80002b6c <sys_sbrk+0x58>
    }
  } else {
    // Lazily allocate memory for this process: increase its memory
    // size but don't allocate memory. If the processes uses the
    // memory, vmfault() will allocate it.
    if(addr + n < addr)
    80002b4a:	97a6                	add	a5,a5,s1
      return -1;
    if(addr + n > TRAPFRAME)
    80002b4c:	02000737          	lui	a4,0x2000
    80002b50:	177d                	addi	a4,a4,-1 # 1ffffff <_entry-0x7e000001>
    80002b52:	0736                	slli	a4,a4,0xd
    80002b54:	02f76a63          	bltu	a4,a5,80002b88 <sys_sbrk+0x74>
    80002b58:	0297e863          	bltu	a5,s1,80002b88 <sys_sbrk+0x74>
      return -1;
    myproc()->sz += n;
    80002b5c:	eebfe0ef          	jal	80001a46 <myproc>
    80002b60:	fd842703          	lw	a4,-40(s0)
    80002b64:	653c                	ld	a5,72(a0)
    80002b66:	97ba                	add	a5,a5,a4
    80002b68:	e53c                	sd	a5,72(a0)
    80002b6a:	a039                	j	80002b78 <sys_sbrk+0x64>
    if(growproc(n) < 0) {
    80002b6c:	fd842503          	lw	a0,-40(s0)
    80002b70:	9f6ff0ef          	jal	80001d66 <growproc>
    80002b74:	00054863          	bltz	a0,80002b84 <sys_sbrk+0x70>
  }
  return addr;
}
    80002b78:	8526                	mv	a0,s1
    80002b7a:	70a2                	ld	ra,40(sp)
    80002b7c:	7402                	ld	s0,32(sp)
    80002b7e:	64e2                	ld	s1,24(sp)
    80002b80:	6145                	addi	sp,sp,48
    80002b82:	8082                	ret
      return -1;
    80002b84:	54fd                	li	s1,-1
    80002b86:	bfcd                	j	80002b78 <sys_sbrk+0x64>
      return -1;
    80002b88:	54fd                	li	s1,-1
    80002b8a:	b7fd                	j	80002b78 <sys_sbrk+0x64>

0000000080002b8c <sys_pause>:

uint64
sys_pause(void)
{
    80002b8c:	7139                	addi	sp,sp,-64
    80002b8e:	fc06                	sd	ra,56(sp)
    80002b90:	f822                	sd	s0,48(sp)
    80002b92:	0080                	addi	s0,sp,64
  int n;
  uint ticks0;

  argint(0, &n);
    80002b94:	fcc40593          	addi	a1,s0,-52
    80002b98:	4501                	li	a0,0
    80002b9a:	e47ff0ef          	jal	800029e0 <argint>
  if(n < 0)
    80002b9e:	fcc42783          	lw	a5,-52(s0)
    80002ba2:	0607c863          	bltz	a5,80002c12 <sys_pause+0x86>
    n = 0;
  acquire(&tickslock);
    80002ba6:	0001d517          	auipc	a0,0x1d
    80002baa:	1c250513          	addi	a0,a0,450 # 8001fd68 <tickslock>
    80002bae:	87afe0ef          	jal	80000c28 <acquire>
  ticks0 = ticks;
  while(ticks - ticks0 < n){
    80002bb2:	fcc42783          	lw	a5,-52(s0)
    80002bb6:	c3b9                	beqz	a5,80002bfc <sys_pause+0x70>
    80002bb8:	f426                	sd	s1,40(sp)
    80002bba:	f04a                	sd	s2,32(sp)
    80002bbc:	ec4e                	sd	s3,24(sp)
  ticks0 = ticks;
    80002bbe:	00005997          	auipc	s3,0x5
    80002bc2:	c7a9a983          	lw	s3,-902(s3) # 80007838 <ticks>
    if(killed(myproc())){
      release(&tickslock);
      return -1;
    }
    sleep(&ticks, &tickslock);
    80002bc6:	0001d917          	auipc	s2,0x1d
    80002bca:	1a290913          	addi	s2,s2,418 # 8001fd68 <tickslock>
    80002bce:	00005497          	auipc	s1,0x5
    80002bd2:	c6a48493          	addi	s1,s1,-918 # 80007838 <ticks>
    if(killed(myproc())){
    80002bd6:	e71fe0ef          	jal	80001a46 <myproc>
    80002bda:	f2cff0ef          	jal	80002306 <killed>
    80002bde:	ed0d                	bnez	a0,80002c18 <sys_pause+0x8c>
    sleep(&ticks, &tickslock);
    80002be0:	85ca                	mv	a1,s2
    80002be2:	8526                	mv	a0,s1
    80002be4:	ce6ff0ef          	jal	800020ca <sleep>
  while(ticks - ticks0 < n){
    80002be8:	409c                	lw	a5,0(s1)
    80002bea:	413787bb          	subw	a5,a5,s3
    80002bee:	fcc42703          	lw	a4,-52(s0)
    80002bf2:	fee7e2e3          	bltu	a5,a4,80002bd6 <sys_pause+0x4a>
    80002bf6:	74a2                	ld	s1,40(sp)
    80002bf8:	7902                	ld	s2,32(sp)
    80002bfa:	69e2                	ld	s3,24(sp)
  }
  release(&tickslock);
    80002bfc:	0001d517          	auipc	a0,0x1d
    80002c00:	16c50513          	addi	a0,a0,364 # 8001fd68 <tickslock>
    80002c04:	8b8fe0ef          	jal	80000cbc <release>
  return 0;
    80002c08:	4501                	li	a0,0
}
    80002c0a:	70e2                	ld	ra,56(sp)
    80002c0c:	7442                	ld	s0,48(sp)
    80002c0e:	6121                	addi	sp,sp,64
    80002c10:	8082                	ret
    n = 0;
    80002c12:	fc042623          	sw	zero,-52(s0)
    80002c16:	bf41                	j	80002ba6 <sys_pause+0x1a>
      release(&tickslock);
    80002c18:	0001d517          	auipc	a0,0x1d
    80002c1c:	15050513          	addi	a0,a0,336 # 8001fd68 <tickslock>
    80002c20:	89cfe0ef          	jal	80000cbc <release>
      return -1;
    80002c24:	557d                	li	a0,-1
    80002c26:	74a2                	ld	s1,40(sp)
    80002c28:	7902                	ld	s2,32(sp)
    80002c2a:	69e2                	ld	s3,24(sp)
    80002c2c:	bff9                	j	80002c0a <sys_pause+0x7e>

0000000080002c2e <sys_kill>:

uint64
sys_kill(void)
{
    80002c2e:	1101                	addi	sp,sp,-32
    80002c30:	ec06                	sd	ra,24(sp)
    80002c32:	e822                	sd	s0,16(sp)
    80002c34:	1000                	addi	s0,sp,32
  int pid;

  argint(0, &pid);
    80002c36:	fec40593          	addi	a1,s0,-20
    80002c3a:	4501                	li	a0,0
    80002c3c:	da5ff0ef          	jal	800029e0 <argint>
  return kkill(pid);
    80002c40:	fec42503          	lw	a0,-20(s0)
    80002c44:	e38ff0ef          	jal	8000227c <kkill>
}
    80002c48:	60e2                	ld	ra,24(sp)
    80002c4a:	6442                	ld	s0,16(sp)
    80002c4c:	6105                	addi	sp,sp,32
    80002c4e:	8082                	ret

0000000080002c50 <sys_uptime>:

// return how many clock tick interrupts have occurred
// since start.
uint64
sys_uptime(void)
{
    80002c50:	1101                	addi	sp,sp,-32
    80002c52:	ec06                	sd	ra,24(sp)
    80002c54:	e822                	sd	s0,16(sp)
    80002c56:	e426                	sd	s1,8(sp)
    80002c58:	1000                	addi	s0,sp,32
  uint xticks;

  acquire(&tickslock);
    80002c5a:	0001d517          	auipc	a0,0x1d
    80002c5e:	10e50513          	addi	a0,a0,270 # 8001fd68 <tickslock>
    80002c62:	fc7fd0ef          	jal	80000c28 <acquire>
  xticks = ticks;
    80002c66:	00005797          	auipc	a5,0x5
    80002c6a:	bd27a783          	lw	a5,-1070(a5) # 80007838 <ticks>
    80002c6e:	84be                	mv	s1,a5
  release(&tickslock);
    80002c70:	0001d517          	auipc	a0,0x1d
    80002c74:	0f850513          	addi	a0,a0,248 # 8001fd68 <tickslock>
    80002c78:	844fe0ef          	jal	80000cbc <release>
  return xticks;
}
    80002c7c:	02049513          	slli	a0,s1,0x20
    80002c80:	9101                	srli	a0,a0,0x20
    80002c82:	60e2                	ld	ra,24(sp)
    80002c84:	6442                	ld	s0,16(sp)
    80002c86:	64a2                	ld	s1,8(sp)
    80002c88:	6105                	addi	sp,sp,32
    80002c8a:	8082                	ret

0000000080002c8c <binit>:
  struct buf head;
} bcache;

void
binit(void)
{
    80002c8c:	7179                	addi	sp,sp,-48
    80002c8e:	f406                	sd	ra,40(sp)
    80002c90:	f022                	sd	s0,32(sp)
    80002c92:	ec26                	sd	s1,24(sp)
    80002c94:	e84a                	sd	s2,16(sp)
    80002c96:	e44e                	sd	s3,8(sp)
    80002c98:	e052                	sd	s4,0(sp)
    80002c9a:	1800                	addi	s0,sp,48
  struct buf *b;

  initlock(&bcache.lock, "bcache");
    80002c9c:	00004597          	auipc	a1,0x4
    80002ca0:	6f458593          	addi	a1,a1,1780 # 80007390 <etext+0x390>
    80002ca4:	0001d517          	auipc	a0,0x1d
    80002ca8:	0dc50513          	addi	a0,a0,220 # 8001fd80 <bcache>
    80002cac:	ef3fd0ef          	jal	80000b9e <initlock>

  // Create linked list of buffers
  bcache.head.prev = &bcache.head;
    80002cb0:	00025797          	auipc	a5,0x25
    80002cb4:	0d078793          	addi	a5,a5,208 # 80027d80 <bcache+0x8000>
    80002cb8:	00025717          	auipc	a4,0x25
    80002cbc:	33070713          	addi	a4,a4,816 # 80027fe8 <bcache+0x8268>
    80002cc0:	2ae7b823          	sd	a4,688(a5)
  bcache.head.next = &bcache.head;
    80002cc4:	2ae7bc23          	sd	a4,696(a5)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002cc8:	0001d497          	auipc	s1,0x1d
    80002ccc:	0d048493          	addi	s1,s1,208 # 8001fd98 <bcache+0x18>
    b->next = bcache.head.next;
    80002cd0:	893e                	mv	s2,a5
    b->prev = &bcache.head;
    80002cd2:	89ba                	mv	s3,a4
    initsleeplock(&b->lock, "buffer");
    80002cd4:	00004a17          	auipc	s4,0x4
    80002cd8:	6c4a0a13          	addi	s4,s4,1732 # 80007398 <etext+0x398>
    b->next = bcache.head.next;
    80002cdc:	2b893783          	ld	a5,696(s2)
    80002ce0:	e8bc                	sd	a5,80(s1)
    b->prev = &bcache.head;
    80002ce2:	0534b423          	sd	s3,72(s1)
    initsleeplock(&b->lock, "buffer");
    80002ce6:	85d2                	mv	a1,s4
    80002ce8:	01048513          	addi	a0,s1,16
    80002cec:	328010ef          	jal	80004014 <initsleeplock>
    bcache.head.next->prev = b;
    80002cf0:	2b893783          	ld	a5,696(s2)
    80002cf4:	e7a4                	sd	s1,72(a5)
    bcache.head.next = b;
    80002cf6:	2a993c23          	sd	s1,696(s2)
  for(b = bcache.buf; b < bcache.buf+NBUF; b++){
    80002cfa:	45848493          	addi	s1,s1,1112
    80002cfe:	fd349fe3          	bne	s1,s3,80002cdc <binit+0x50>
  }
}
    80002d02:	70a2                	ld	ra,40(sp)
    80002d04:	7402                	ld	s0,32(sp)
    80002d06:	64e2                	ld	s1,24(sp)
    80002d08:	6942                	ld	s2,16(sp)
    80002d0a:	69a2                	ld	s3,8(sp)
    80002d0c:	6a02                	ld	s4,0(sp)
    80002d0e:	6145                	addi	sp,sp,48
    80002d10:	8082                	ret

0000000080002d12 <bread>:
}

// Return a locked buf with the contents of the indicated block.
struct buf*
bread(uint dev, uint blockno)
{
    80002d12:	7179                	addi	sp,sp,-48
    80002d14:	f406                	sd	ra,40(sp)
    80002d16:	f022                	sd	s0,32(sp)
    80002d18:	ec26                	sd	s1,24(sp)
    80002d1a:	e84a                	sd	s2,16(sp)
    80002d1c:	e44e                	sd	s3,8(sp)
    80002d1e:	1800                	addi	s0,sp,48
    80002d20:	892a                	mv	s2,a0
    80002d22:	89ae                	mv	s3,a1
  acquire(&bcache.lock);
    80002d24:	0001d517          	auipc	a0,0x1d
    80002d28:	05c50513          	addi	a0,a0,92 # 8001fd80 <bcache>
    80002d2c:	efdfd0ef          	jal	80000c28 <acquire>
  for(b = bcache.head.next; b != &bcache.head; b = b->next){
    80002d30:	00025497          	auipc	s1,0x25
    80002d34:	3084b483          	ld	s1,776(s1) # 80028038 <bcache+0x82b8>
    80002d38:	00025797          	auipc	a5,0x25
    80002d3c:	2b078793          	addi	a5,a5,688 # 80027fe8 <bcache+0x8268>
    80002d40:	02f48b63          	beq	s1,a5,80002d76 <bread+0x64>
    80002d44:	873e                	mv	a4,a5
    80002d46:	a021                	j	80002d4e <bread+0x3c>
    80002d48:	68a4                	ld	s1,80(s1)
    80002d4a:	02e48663          	beq	s1,a4,80002d76 <bread+0x64>
    if(b->dev == dev && b->blockno == blockno){
    80002d4e:	449c                	lw	a5,8(s1)
    80002d50:	ff279ce3          	bne	a5,s2,80002d48 <bread+0x36>
    80002d54:	44dc                	lw	a5,12(s1)
    80002d56:	ff3799e3          	bne	a5,s3,80002d48 <bread+0x36>
      b->refcnt++;
    80002d5a:	40bc                	lw	a5,64(s1)
    80002d5c:	2785                	addiw	a5,a5,1
    80002d5e:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002d60:	0001d517          	auipc	a0,0x1d
    80002d64:	02050513          	addi	a0,a0,32 # 8001fd80 <bcache>
    80002d68:	f55fd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002d6c:	01048513          	addi	a0,s1,16
    80002d70:	2da010ef          	jal	8000404a <acquiresleep>
      return b;
    80002d74:	a889                	j	80002dc6 <bread+0xb4>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002d76:	00025497          	auipc	s1,0x25
    80002d7a:	2ba4b483          	ld	s1,698(s1) # 80028030 <bcache+0x82b0>
    80002d7e:	00025797          	auipc	a5,0x25
    80002d82:	26a78793          	addi	a5,a5,618 # 80027fe8 <bcache+0x8268>
    80002d86:	00f48863          	beq	s1,a5,80002d96 <bread+0x84>
    80002d8a:	873e                	mv	a4,a5
    if(b->refcnt == 0) {
    80002d8c:	40bc                	lw	a5,64(s1)
    80002d8e:	cb91                	beqz	a5,80002da2 <bread+0x90>
  for(b = bcache.head.prev; b != &bcache.head; b = b->prev){
    80002d90:	64a4                	ld	s1,72(s1)
    80002d92:	fee49de3          	bne	s1,a4,80002d8c <bread+0x7a>
  panic("bget: no buffers");
    80002d96:	00004517          	auipc	a0,0x4
    80002d9a:	60a50513          	addi	a0,a0,1546 # 800073a0 <etext+0x3a0>
    80002d9e:	a87fd0ef          	jal	80000824 <panic>
      b->dev = dev;
    80002da2:	0124a423          	sw	s2,8(s1)
      b->blockno = blockno;
    80002da6:	0134a623          	sw	s3,12(s1)
      b->valid = 0;
    80002daa:	0004a023          	sw	zero,0(s1)
      b->refcnt = 1;
    80002dae:	4785                	li	a5,1
    80002db0:	c0bc                	sw	a5,64(s1)
      release(&bcache.lock);
    80002db2:	0001d517          	auipc	a0,0x1d
    80002db6:	fce50513          	addi	a0,a0,-50 # 8001fd80 <bcache>
    80002dba:	f03fd0ef          	jal	80000cbc <release>
      acquiresleep(&b->lock);
    80002dbe:	01048513          	addi	a0,s1,16
    80002dc2:	288010ef          	jal	8000404a <acquiresleep>
  struct buf *b;

  b = bget(dev, blockno);
  if(!b->valid) {
    80002dc6:	409c                	lw	a5,0(s1)
    80002dc8:	cb89                	beqz	a5,80002dda <bread+0xc8>
    virtio_disk_rw(b, 0);
    b->valid = 1;
  }
  return b;
}
    80002dca:	8526                	mv	a0,s1
    80002dcc:	70a2                	ld	ra,40(sp)
    80002dce:	7402                	ld	s0,32(sp)
    80002dd0:	64e2                	ld	s1,24(sp)
    80002dd2:	6942                	ld	s2,16(sp)
    80002dd4:	69a2                	ld	s3,8(sp)
    80002dd6:	6145                	addi	sp,sp,48
    80002dd8:	8082                	ret
    virtio_disk_rw(b, 0);
    80002dda:	4581                	li	a1,0
    80002ddc:	8526                	mv	a0,s1
    80002dde:	2b3020ef          	jal	80005890 <virtio_disk_rw>
    b->valid = 1;
    80002de2:	4785                	li	a5,1
    80002de4:	c09c                	sw	a5,0(s1)
  return b;
    80002de6:	b7d5                	j	80002dca <bread+0xb8>

0000000080002de8 <bwrite>:

// Write b's contents to disk.  Must be locked.
void
bwrite(struct buf *b)
{
    80002de8:	1101                	addi	sp,sp,-32
    80002dea:	ec06                	sd	ra,24(sp)
    80002dec:	e822                	sd	s0,16(sp)
    80002dee:	e426                	sd	s1,8(sp)
    80002df0:	1000                	addi	s0,sp,32
    80002df2:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002df4:	0541                	addi	a0,a0,16
    80002df6:	2d2010ef          	jal	800040c8 <holdingsleep>
    80002dfa:	c911                	beqz	a0,80002e0e <bwrite+0x26>
    panic("bwrite");
  virtio_disk_rw(b, 1);
    80002dfc:	4585                	li	a1,1
    80002dfe:	8526                	mv	a0,s1
    80002e00:	291020ef          	jal	80005890 <virtio_disk_rw>
}
    80002e04:	60e2                	ld	ra,24(sp)
    80002e06:	6442                	ld	s0,16(sp)
    80002e08:	64a2                	ld	s1,8(sp)
    80002e0a:	6105                	addi	sp,sp,32
    80002e0c:	8082                	ret
    panic("bwrite");
    80002e0e:	00004517          	auipc	a0,0x4
    80002e12:	5aa50513          	addi	a0,a0,1450 # 800073b8 <etext+0x3b8>
    80002e16:	a0ffd0ef          	jal	80000824 <panic>

0000000080002e1a <brelse>:

// Release a locked buffer.
// Move to the head of the most-recently-used list.
void
brelse(struct buf *b)
{
    80002e1a:	1101                	addi	sp,sp,-32
    80002e1c:	ec06                	sd	ra,24(sp)
    80002e1e:	e822                	sd	s0,16(sp)
    80002e20:	e426                	sd	s1,8(sp)
    80002e22:	e04a                	sd	s2,0(sp)
    80002e24:	1000                	addi	s0,sp,32
    80002e26:	84aa                	mv	s1,a0
  if(!holdingsleep(&b->lock))
    80002e28:	01050913          	addi	s2,a0,16
    80002e2c:	854a                	mv	a0,s2
    80002e2e:	29a010ef          	jal	800040c8 <holdingsleep>
    80002e32:	c125                	beqz	a0,80002e92 <brelse+0x78>
    panic("brelse");

  releasesleep(&b->lock);
    80002e34:	854a                	mv	a0,s2
    80002e36:	25a010ef          	jal	80004090 <releasesleep>

  acquire(&bcache.lock);
    80002e3a:	0001d517          	auipc	a0,0x1d
    80002e3e:	f4650513          	addi	a0,a0,-186 # 8001fd80 <bcache>
    80002e42:	de7fd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002e46:	40bc                	lw	a5,64(s1)
    80002e48:	37fd                	addiw	a5,a5,-1
    80002e4a:	c0bc                	sw	a5,64(s1)
  if (b->refcnt == 0) {
    80002e4c:	e79d                	bnez	a5,80002e7a <brelse+0x60>
    // no one is waiting for it.
    b->next->prev = b->prev;
    80002e4e:	68b8                	ld	a4,80(s1)
    80002e50:	64bc                	ld	a5,72(s1)
    80002e52:	e73c                	sd	a5,72(a4)
    b->prev->next = b->next;
    80002e54:	68b8                	ld	a4,80(s1)
    80002e56:	ebb8                	sd	a4,80(a5)
    b->next = bcache.head.next;
    80002e58:	00025797          	auipc	a5,0x25
    80002e5c:	f2878793          	addi	a5,a5,-216 # 80027d80 <bcache+0x8000>
    80002e60:	2b87b703          	ld	a4,696(a5)
    80002e64:	e8b8                	sd	a4,80(s1)
    b->prev = &bcache.head;
    80002e66:	00025717          	auipc	a4,0x25
    80002e6a:	18270713          	addi	a4,a4,386 # 80027fe8 <bcache+0x8268>
    80002e6e:	e4b8                	sd	a4,72(s1)
    bcache.head.next->prev = b;
    80002e70:	2b87b703          	ld	a4,696(a5)
    80002e74:	e724                	sd	s1,72(a4)
    bcache.head.next = b;
    80002e76:	2a97bc23          	sd	s1,696(a5)
  }
  
  release(&bcache.lock);
    80002e7a:	0001d517          	auipc	a0,0x1d
    80002e7e:	f0650513          	addi	a0,a0,-250 # 8001fd80 <bcache>
    80002e82:	e3bfd0ef          	jal	80000cbc <release>
}
    80002e86:	60e2                	ld	ra,24(sp)
    80002e88:	6442                	ld	s0,16(sp)
    80002e8a:	64a2                	ld	s1,8(sp)
    80002e8c:	6902                	ld	s2,0(sp)
    80002e8e:	6105                	addi	sp,sp,32
    80002e90:	8082                	ret
    panic("brelse");
    80002e92:	00004517          	auipc	a0,0x4
    80002e96:	52e50513          	addi	a0,a0,1326 # 800073c0 <etext+0x3c0>
    80002e9a:	98bfd0ef          	jal	80000824 <panic>

0000000080002e9e <bpin>:

void
bpin(struct buf *b) {
    80002e9e:	1101                	addi	sp,sp,-32
    80002ea0:	ec06                	sd	ra,24(sp)
    80002ea2:	e822                	sd	s0,16(sp)
    80002ea4:	e426                	sd	s1,8(sp)
    80002ea6:	1000                	addi	s0,sp,32
    80002ea8:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002eaa:	0001d517          	auipc	a0,0x1d
    80002eae:	ed650513          	addi	a0,a0,-298 # 8001fd80 <bcache>
    80002eb2:	d77fd0ef          	jal	80000c28 <acquire>
  b->refcnt++;
    80002eb6:	40bc                	lw	a5,64(s1)
    80002eb8:	2785                	addiw	a5,a5,1
    80002eba:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002ebc:	0001d517          	auipc	a0,0x1d
    80002ec0:	ec450513          	addi	a0,a0,-316 # 8001fd80 <bcache>
    80002ec4:	df9fd0ef          	jal	80000cbc <release>
}
    80002ec8:	60e2                	ld	ra,24(sp)
    80002eca:	6442                	ld	s0,16(sp)
    80002ecc:	64a2                	ld	s1,8(sp)
    80002ece:	6105                	addi	sp,sp,32
    80002ed0:	8082                	ret

0000000080002ed2 <bunpin>:

void
bunpin(struct buf *b) {
    80002ed2:	1101                	addi	sp,sp,-32
    80002ed4:	ec06                	sd	ra,24(sp)
    80002ed6:	e822                	sd	s0,16(sp)
    80002ed8:	e426                	sd	s1,8(sp)
    80002eda:	1000                	addi	s0,sp,32
    80002edc:	84aa                	mv	s1,a0
  acquire(&bcache.lock);
    80002ede:	0001d517          	auipc	a0,0x1d
    80002ee2:	ea250513          	addi	a0,a0,-350 # 8001fd80 <bcache>
    80002ee6:	d43fd0ef          	jal	80000c28 <acquire>
  b->refcnt--;
    80002eea:	40bc                	lw	a5,64(s1)
    80002eec:	37fd                	addiw	a5,a5,-1
    80002eee:	c0bc                	sw	a5,64(s1)
  release(&bcache.lock);
    80002ef0:	0001d517          	auipc	a0,0x1d
    80002ef4:	e9050513          	addi	a0,a0,-368 # 8001fd80 <bcache>
    80002ef8:	dc5fd0ef          	jal	80000cbc <release>
}
    80002efc:	60e2                	ld	ra,24(sp)
    80002efe:	6442                	ld	s0,16(sp)
    80002f00:	64a2                	ld	s1,8(sp)
    80002f02:	6105                	addi	sp,sp,32
    80002f04:	8082                	ret

0000000080002f06 <bfree>:
}

// Free a disk block.
static void
bfree(int dev, uint b)
{
    80002f06:	1101                	addi	sp,sp,-32
    80002f08:	ec06                	sd	ra,24(sp)
    80002f0a:	e822                	sd	s0,16(sp)
    80002f0c:	e426                	sd	s1,8(sp)
    80002f0e:	e04a                	sd	s2,0(sp)
    80002f10:	1000                	addi	s0,sp,32
    80002f12:	84ae                	mv	s1,a1
  struct buf *bp;
  int bi, m;

  bp = bread(dev, BBLOCK(b, sb));
    80002f14:	00d5d79b          	srliw	a5,a1,0xd
    80002f18:	00025597          	auipc	a1,0x25
    80002f1c:	5445a583          	lw	a1,1348(a1) # 8002845c <sb+0x1c>
    80002f20:	9dbd                	addw	a1,a1,a5
    80002f22:	df1ff0ef          	jal	80002d12 <bread>
  bi = b % BPB;
  m = 1 << (bi % 8);
    80002f26:	0074f713          	andi	a4,s1,7
    80002f2a:	4785                	li	a5,1
    80002f2c:	00e797bb          	sllw	a5,a5,a4
  bi = b % BPB;
    80002f30:	14ce                	slli	s1,s1,0x33
  if((bp->data[bi/8] & m) == 0)
    80002f32:	90d9                	srli	s1,s1,0x36
    80002f34:	00950733          	add	a4,a0,s1
    80002f38:	05874703          	lbu	a4,88(a4)
    80002f3c:	00e7f6b3          	and	a3,a5,a4
    80002f40:	c29d                	beqz	a3,80002f66 <bfree+0x60>
    80002f42:	892a                	mv	s2,a0
    panic("freeing free block");
  bp->data[bi/8] &= ~m;
    80002f44:	94aa                	add	s1,s1,a0
    80002f46:	fff7c793          	not	a5,a5
    80002f4a:	8f7d                	and	a4,a4,a5
    80002f4c:	04e48c23          	sb	a4,88(s1)
  log_write(bp);
    80002f50:	000010ef          	jal	80003f50 <log_write>
  brelse(bp);
    80002f54:	854a                	mv	a0,s2
    80002f56:	ec5ff0ef          	jal	80002e1a <brelse>
}
    80002f5a:	60e2                	ld	ra,24(sp)
    80002f5c:	6442                	ld	s0,16(sp)
    80002f5e:	64a2                	ld	s1,8(sp)
    80002f60:	6902                	ld	s2,0(sp)
    80002f62:	6105                	addi	sp,sp,32
    80002f64:	8082                	ret
    panic("freeing free block");
    80002f66:	00004517          	auipc	a0,0x4
    80002f6a:	46250513          	addi	a0,a0,1122 # 800073c8 <etext+0x3c8>
    80002f6e:	8b7fd0ef          	jal	80000824 <panic>

0000000080002f72 <balloc>:
{
    80002f72:	715d                	addi	sp,sp,-80
    80002f74:	e486                	sd	ra,72(sp)
    80002f76:	e0a2                	sd	s0,64(sp)
    80002f78:	fc26                	sd	s1,56(sp)
    80002f7a:	0880                	addi	s0,sp,80
  for(b = 0; b < sb.size; b += BPB){
    80002f7c:	00025797          	auipc	a5,0x25
    80002f80:	4c87a783          	lw	a5,1224(a5) # 80028444 <sb+0x4>
    80002f84:	0e078263          	beqz	a5,80003068 <balloc+0xf6>
    80002f88:	f84a                	sd	s2,48(sp)
    80002f8a:	f44e                	sd	s3,40(sp)
    80002f8c:	f052                	sd	s4,32(sp)
    80002f8e:	ec56                	sd	s5,24(sp)
    80002f90:	e85a                	sd	s6,16(sp)
    80002f92:	e45e                	sd	s7,8(sp)
    80002f94:	e062                	sd	s8,0(sp)
    80002f96:	8baa                	mv	s7,a0
    80002f98:	4a81                	li	s5,0
    bp = bread(dev, BBLOCK(b, sb));
    80002f9a:	00025b17          	auipc	s6,0x25
    80002f9e:	4a6b0b13          	addi	s6,s6,1190 # 80028440 <sb>
      m = 1 << (bi % 8);
    80002fa2:	4985                	li	s3,1
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80002fa4:	6a09                	lui	s4,0x2
  for(b = 0; b < sb.size; b += BPB){
    80002fa6:	6c09                	lui	s8,0x2
    80002fa8:	a09d                	j	8000300e <balloc+0x9c>
        bp->data[bi/8] |= m;  // Mark block in use.
    80002faa:	97ca                	add	a5,a5,s2
    80002fac:	8e55                	or	a2,a2,a3
    80002fae:	04c78c23          	sb	a2,88(a5)
        log_write(bp);
    80002fb2:	854a                	mv	a0,s2
    80002fb4:	79d000ef          	jal	80003f50 <log_write>
        brelse(bp);
    80002fb8:	854a                	mv	a0,s2
    80002fba:	e61ff0ef          	jal	80002e1a <brelse>
  bp = bread(dev, bno);
    80002fbe:	85a6                	mv	a1,s1
    80002fc0:	855e                	mv	a0,s7
    80002fc2:	d51ff0ef          	jal	80002d12 <bread>
    80002fc6:	892a                	mv	s2,a0
  memset(bp->data, 0, BSIZE);
    80002fc8:	40000613          	li	a2,1024
    80002fcc:	4581                	li	a1,0
    80002fce:	05850513          	addi	a0,a0,88
    80002fd2:	d27fd0ef          	jal	80000cf8 <memset>
  log_write(bp);
    80002fd6:	854a                	mv	a0,s2
    80002fd8:	779000ef          	jal	80003f50 <log_write>
  brelse(bp);
    80002fdc:	854a                	mv	a0,s2
    80002fde:	e3dff0ef          	jal	80002e1a <brelse>
}
    80002fe2:	7942                	ld	s2,48(sp)
    80002fe4:	79a2                	ld	s3,40(sp)
    80002fe6:	7a02                	ld	s4,32(sp)
    80002fe8:	6ae2                	ld	s5,24(sp)
    80002fea:	6b42                	ld	s6,16(sp)
    80002fec:	6ba2                	ld	s7,8(sp)
    80002fee:	6c02                	ld	s8,0(sp)
}
    80002ff0:	8526                	mv	a0,s1
    80002ff2:	60a6                	ld	ra,72(sp)
    80002ff4:	6406                	ld	s0,64(sp)
    80002ff6:	74e2                	ld	s1,56(sp)
    80002ff8:	6161                	addi	sp,sp,80
    80002ffa:	8082                	ret
    brelse(bp);
    80002ffc:	854a                	mv	a0,s2
    80002ffe:	e1dff0ef          	jal	80002e1a <brelse>
  for(b = 0; b < sb.size; b += BPB){
    80003002:	015c0abb          	addw	s5,s8,s5
    80003006:	004b2783          	lw	a5,4(s6)
    8000300a:	04faf863          	bgeu	s5,a5,8000305a <balloc+0xe8>
    bp = bread(dev, BBLOCK(b, sb));
    8000300e:	40dad59b          	sraiw	a1,s5,0xd
    80003012:	01cb2783          	lw	a5,28(s6)
    80003016:	9dbd                	addw	a1,a1,a5
    80003018:	855e                	mv	a0,s7
    8000301a:	cf9ff0ef          	jal	80002d12 <bread>
    8000301e:	892a                	mv	s2,a0
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003020:	004b2503          	lw	a0,4(s6)
    80003024:	84d6                	mv	s1,s5
    80003026:	4701                	li	a4,0
    80003028:	fca4fae3          	bgeu	s1,a0,80002ffc <balloc+0x8a>
      m = 1 << (bi % 8);
    8000302c:	00777693          	andi	a3,a4,7
    80003030:	00d996bb          	sllw	a3,s3,a3
      if((bp->data[bi/8] & m) == 0){  // Is block free?
    80003034:	41f7579b          	sraiw	a5,a4,0x1f
    80003038:	01d7d79b          	srliw	a5,a5,0x1d
    8000303c:	9fb9                	addw	a5,a5,a4
    8000303e:	4037d79b          	sraiw	a5,a5,0x3
    80003042:	00f90633          	add	a2,s2,a5
    80003046:	05864603          	lbu	a2,88(a2)
    8000304a:	00c6f5b3          	and	a1,a3,a2
    8000304e:	ddb1                	beqz	a1,80002faa <balloc+0x38>
    for(bi = 0; bi < BPB && b + bi < sb.size; bi++){
    80003050:	2705                	addiw	a4,a4,1
    80003052:	2485                	addiw	s1,s1,1
    80003054:	fd471ae3          	bne	a4,s4,80003028 <balloc+0xb6>
    80003058:	b755                	j	80002ffc <balloc+0x8a>
    8000305a:	7942                	ld	s2,48(sp)
    8000305c:	79a2                	ld	s3,40(sp)
    8000305e:	7a02                	ld	s4,32(sp)
    80003060:	6ae2                	ld	s5,24(sp)
    80003062:	6b42                	ld	s6,16(sp)
    80003064:	6ba2                	ld	s7,8(sp)
    80003066:	6c02                	ld	s8,0(sp)
  printf("balloc: out of blocks\n");
    80003068:	00004517          	auipc	a0,0x4
    8000306c:	37850513          	addi	a0,a0,888 # 800073e0 <etext+0x3e0>
    80003070:	c8afd0ef          	jal	800004fa <printf>
  return 0;
    80003074:	4481                	li	s1,0
    80003076:	bfad                	j	80002ff0 <balloc+0x7e>

0000000080003078 <bmap>:
// Return the disk block address of the nth block in inode ip.
// If there is no such block, bmap allocates one.
// returns 0 if out of disk space.
static uint
bmap(struct inode *ip, uint bn)
{
    80003078:	7179                	addi	sp,sp,-48
    8000307a:	f406                	sd	ra,40(sp)
    8000307c:	f022                	sd	s0,32(sp)
    8000307e:	ec26                	sd	s1,24(sp)
    80003080:	e84a                	sd	s2,16(sp)
    80003082:	e44e                	sd	s3,8(sp)
    80003084:	1800                	addi	s0,sp,48
    80003086:	892a                	mv	s2,a0
  uint addr, *a;
  struct buf *bp;

  if(bn < NDIRECT){
    80003088:	47ad                	li	a5,11
    8000308a:	02b7e363          	bltu	a5,a1,800030b0 <bmap+0x38>
    if((addr = ip->addrs[bn]) == 0){
    8000308e:	02059793          	slli	a5,a1,0x20
    80003092:	01e7d593          	srli	a1,a5,0x1e
    80003096:	00b509b3          	add	s3,a0,a1
    8000309a:	0509a483          	lw	s1,80(s3)
    8000309e:	e0b5                	bnez	s1,80003102 <bmap+0x8a>
      addr = balloc(ip->dev);
    800030a0:	4108                	lw	a0,0(a0)
    800030a2:	ed1ff0ef          	jal	80002f72 <balloc>
    800030a6:	84aa                	mv	s1,a0
      if(addr == 0)
    800030a8:	cd29                	beqz	a0,80003102 <bmap+0x8a>
        return 0;
      ip->addrs[bn] = addr;
    800030aa:	04a9a823          	sw	a0,80(s3)
    800030ae:	a891                	j	80003102 <bmap+0x8a>
    }
    return addr;
  }
  bn -= NDIRECT;
    800030b0:	ff45879b          	addiw	a5,a1,-12
    800030b4:	873e                	mv	a4,a5
    800030b6:	89be                	mv	s3,a5

  if(bn < NINDIRECT){
    800030b8:	0ff00793          	li	a5,255
    800030bc:	06e7e763          	bltu	a5,a4,8000312a <bmap+0xb2>
    // Load indirect block, allocating if necessary.
    if((addr = ip->addrs[NDIRECT]) == 0){
    800030c0:	08052483          	lw	s1,128(a0)
    800030c4:	e891                	bnez	s1,800030d8 <bmap+0x60>
      addr = balloc(ip->dev);
    800030c6:	4108                	lw	a0,0(a0)
    800030c8:	eabff0ef          	jal	80002f72 <balloc>
    800030cc:	84aa                	mv	s1,a0
      if(addr == 0)
    800030ce:	c915                	beqz	a0,80003102 <bmap+0x8a>
    800030d0:	e052                	sd	s4,0(sp)
        return 0;
      ip->addrs[NDIRECT] = addr;
    800030d2:	08a92023          	sw	a0,128(s2)
    800030d6:	a011                	j	800030da <bmap+0x62>
    800030d8:	e052                	sd	s4,0(sp)
    }
    bp = bread(ip->dev, addr);
    800030da:	85a6                	mv	a1,s1
    800030dc:	00092503          	lw	a0,0(s2)
    800030e0:	c33ff0ef          	jal	80002d12 <bread>
    800030e4:	8a2a                	mv	s4,a0
    a = (uint*)bp->data;
    800030e6:	05850793          	addi	a5,a0,88
    if((addr = a[bn]) == 0){
    800030ea:	02099713          	slli	a4,s3,0x20
    800030ee:	01e75593          	srli	a1,a4,0x1e
    800030f2:	97ae                	add	a5,a5,a1
    800030f4:	89be                	mv	s3,a5
    800030f6:	4384                	lw	s1,0(a5)
    800030f8:	cc89                	beqz	s1,80003112 <bmap+0x9a>
      if(addr){
        a[bn] = addr;
        log_write(bp);
      }
    }
    brelse(bp);
    800030fa:	8552                	mv	a0,s4
    800030fc:	d1fff0ef          	jal	80002e1a <brelse>
    return addr;
    80003100:	6a02                	ld	s4,0(sp)
  }

  panic("bmap: out of range");
}
    80003102:	8526                	mv	a0,s1
    80003104:	70a2                	ld	ra,40(sp)
    80003106:	7402                	ld	s0,32(sp)
    80003108:	64e2                	ld	s1,24(sp)
    8000310a:	6942                	ld	s2,16(sp)
    8000310c:	69a2                	ld	s3,8(sp)
    8000310e:	6145                	addi	sp,sp,48
    80003110:	8082                	ret
      addr = balloc(ip->dev);
    80003112:	00092503          	lw	a0,0(s2)
    80003116:	e5dff0ef          	jal	80002f72 <balloc>
    8000311a:	84aa                	mv	s1,a0
      if(addr){
    8000311c:	dd79                	beqz	a0,800030fa <bmap+0x82>
        a[bn] = addr;
    8000311e:	00a9a023          	sw	a0,0(s3)
        log_write(bp);
    80003122:	8552                	mv	a0,s4
    80003124:	62d000ef          	jal	80003f50 <log_write>
    80003128:	bfc9                	j	800030fa <bmap+0x82>
    8000312a:	e052                	sd	s4,0(sp)
  panic("bmap: out of range");
    8000312c:	00004517          	auipc	a0,0x4
    80003130:	2cc50513          	addi	a0,a0,716 # 800073f8 <etext+0x3f8>
    80003134:	ef0fd0ef          	jal	80000824 <panic>

0000000080003138 <iget>:
{
    80003138:	7179                	addi	sp,sp,-48
    8000313a:	f406                	sd	ra,40(sp)
    8000313c:	f022                	sd	s0,32(sp)
    8000313e:	ec26                	sd	s1,24(sp)
    80003140:	e84a                	sd	s2,16(sp)
    80003142:	e44e                	sd	s3,8(sp)
    80003144:	e052                	sd	s4,0(sp)
    80003146:	1800                	addi	s0,sp,48
    80003148:	892a                	mv	s2,a0
    8000314a:	8a2e                	mv	s4,a1
  acquire(&itable.lock);
    8000314c:	00025517          	auipc	a0,0x25
    80003150:	31450513          	addi	a0,a0,788 # 80028460 <itable>
    80003154:	ad5fd0ef          	jal	80000c28 <acquire>
  empty = 0;
    80003158:	4981                	li	s3,0
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    8000315a:	00025497          	auipc	s1,0x25
    8000315e:	31e48493          	addi	s1,s1,798 # 80028478 <itable+0x18>
    80003162:	00027697          	auipc	a3,0x27
    80003166:	da668693          	addi	a3,a3,-602 # 80029f08 <log>
    8000316a:	a809                	j	8000317c <iget+0x44>
    if(empty == 0 && ip->ref == 0)    // Remember empty slot.
    8000316c:	e781                	bnez	a5,80003174 <iget+0x3c>
    8000316e:	00099363          	bnez	s3,80003174 <iget+0x3c>
      empty = ip;
    80003172:	89a6                	mv	s3,s1
  for(ip = &itable.inode[0]; ip < &itable.inode[NINODE]; ip++){
    80003174:	08848493          	addi	s1,s1,136
    80003178:	02d48563          	beq	s1,a3,800031a2 <iget+0x6a>
    if(ip->ref > 0 && ip->dev == dev && ip->inum == inum){
    8000317c:	449c                	lw	a5,8(s1)
    8000317e:	fef057e3          	blez	a5,8000316c <iget+0x34>
    80003182:	4098                	lw	a4,0(s1)
    80003184:	ff2718e3          	bne	a4,s2,80003174 <iget+0x3c>
    80003188:	40d8                	lw	a4,4(s1)
    8000318a:	ff4715e3          	bne	a4,s4,80003174 <iget+0x3c>
      ip->ref++;
    8000318e:	2785                	addiw	a5,a5,1
    80003190:	c49c                	sw	a5,8(s1)
      release(&itable.lock);
    80003192:	00025517          	auipc	a0,0x25
    80003196:	2ce50513          	addi	a0,a0,718 # 80028460 <itable>
    8000319a:	b23fd0ef          	jal	80000cbc <release>
      return ip;
    8000319e:	89a6                	mv	s3,s1
    800031a0:	a015                	j	800031c4 <iget+0x8c>
  if(empty == 0)
    800031a2:	02098a63          	beqz	s3,800031d6 <iget+0x9e>
  ip->dev = dev;
    800031a6:	0129a023          	sw	s2,0(s3)
  ip->inum = inum;
    800031aa:	0149a223          	sw	s4,4(s3)
  ip->ref = 1;
    800031ae:	4785                	li	a5,1
    800031b0:	00f9a423          	sw	a5,8(s3)
  ip->valid = 0;
    800031b4:	0409a023          	sw	zero,64(s3)
  release(&itable.lock);
    800031b8:	00025517          	auipc	a0,0x25
    800031bc:	2a850513          	addi	a0,a0,680 # 80028460 <itable>
    800031c0:	afdfd0ef          	jal	80000cbc <release>
}
    800031c4:	854e                	mv	a0,s3
    800031c6:	70a2                	ld	ra,40(sp)
    800031c8:	7402                	ld	s0,32(sp)
    800031ca:	64e2                	ld	s1,24(sp)
    800031cc:	6942                	ld	s2,16(sp)
    800031ce:	69a2                	ld	s3,8(sp)
    800031d0:	6a02                	ld	s4,0(sp)
    800031d2:	6145                	addi	sp,sp,48
    800031d4:	8082                	ret
    panic("iget: no inodes");
    800031d6:	00004517          	auipc	a0,0x4
    800031da:	23a50513          	addi	a0,a0,570 # 80007410 <etext+0x410>
    800031de:	e46fd0ef          	jal	80000824 <panic>

00000000800031e2 <iinit>:
{
    800031e2:	7179                	addi	sp,sp,-48
    800031e4:	f406                	sd	ra,40(sp)
    800031e6:	f022                	sd	s0,32(sp)
    800031e8:	ec26                	sd	s1,24(sp)
    800031ea:	e84a                	sd	s2,16(sp)
    800031ec:	e44e                	sd	s3,8(sp)
    800031ee:	1800                	addi	s0,sp,48
  initlock(&itable.lock, "itable");
    800031f0:	00004597          	auipc	a1,0x4
    800031f4:	23058593          	addi	a1,a1,560 # 80007420 <etext+0x420>
    800031f8:	00025517          	auipc	a0,0x25
    800031fc:	26850513          	addi	a0,a0,616 # 80028460 <itable>
    80003200:	99ffd0ef          	jal	80000b9e <initlock>
  for(i = 0; i < NINODE; i++) {
    80003204:	00025497          	auipc	s1,0x25
    80003208:	28448493          	addi	s1,s1,644 # 80028488 <itable+0x28>
    8000320c:	00027997          	auipc	s3,0x27
    80003210:	d0c98993          	addi	s3,s3,-756 # 80029f18 <log+0x10>
    initsleeplock(&itable.inode[i].lock, "inode");
    80003214:	00004917          	auipc	s2,0x4
    80003218:	21490913          	addi	s2,s2,532 # 80007428 <etext+0x428>
    8000321c:	85ca                	mv	a1,s2
    8000321e:	8526                	mv	a0,s1
    80003220:	5f5000ef          	jal	80004014 <initsleeplock>
  for(i = 0; i < NINODE; i++) {
    80003224:	08848493          	addi	s1,s1,136
    80003228:	ff349ae3          	bne	s1,s3,8000321c <iinit+0x3a>
}
    8000322c:	70a2                	ld	ra,40(sp)
    8000322e:	7402                	ld	s0,32(sp)
    80003230:	64e2                	ld	s1,24(sp)
    80003232:	6942                	ld	s2,16(sp)
    80003234:	69a2                	ld	s3,8(sp)
    80003236:	6145                	addi	sp,sp,48
    80003238:	8082                	ret

000000008000323a <ialloc>:
{
    8000323a:	7139                	addi	sp,sp,-64
    8000323c:	fc06                	sd	ra,56(sp)
    8000323e:	f822                	sd	s0,48(sp)
    80003240:	0080                	addi	s0,sp,64
  for(inum = 1; inum < sb.ninodes; inum++){
    80003242:	00025717          	auipc	a4,0x25
    80003246:	20a72703          	lw	a4,522(a4) # 8002844c <sb+0xc>
    8000324a:	4785                	li	a5,1
    8000324c:	06e7f063          	bgeu	a5,a4,800032ac <ialloc+0x72>
    80003250:	f426                	sd	s1,40(sp)
    80003252:	f04a                	sd	s2,32(sp)
    80003254:	ec4e                	sd	s3,24(sp)
    80003256:	e852                	sd	s4,16(sp)
    80003258:	e456                	sd	s5,8(sp)
    8000325a:	e05a                	sd	s6,0(sp)
    8000325c:	8aaa                	mv	s5,a0
    8000325e:	8b2e                	mv	s6,a1
    80003260:	893e                	mv	s2,a5
    bp = bread(dev, IBLOCK(inum, sb));
    80003262:	00025a17          	auipc	s4,0x25
    80003266:	1dea0a13          	addi	s4,s4,478 # 80028440 <sb>
    8000326a:	00495593          	srli	a1,s2,0x4
    8000326e:	018a2783          	lw	a5,24(s4)
    80003272:	9dbd                	addw	a1,a1,a5
    80003274:	8556                	mv	a0,s5
    80003276:	a9dff0ef          	jal	80002d12 <bread>
    8000327a:	84aa                	mv	s1,a0
    dip = (struct dinode*)bp->data + inum%IPB;
    8000327c:	05850993          	addi	s3,a0,88
    80003280:	00f97793          	andi	a5,s2,15
    80003284:	079a                	slli	a5,a5,0x6
    80003286:	99be                	add	s3,s3,a5
    if(dip->type == 0){  // a free inode
    80003288:	00099783          	lh	a5,0(s3)
    8000328c:	cb9d                	beqz	a5,800032c2 <ialloc+0x88>
    brelse(bp);
    8000328e:	b8dff0ef          	jal	80002e1a <brelse>
  for(inum = 1; inum < sb.ninodes; inum++){
    80003292:	0905                	addi	s2,s2,1
    80003294:	00ca2703          	lw	a4,12(s4)
    80003298:	0009079b          	sext.w	a5,s2
    8000329c:	fce7e7e3          	bltu	a5,a4,8000326a <ialloc+0x30>
    800032a0:	74a2                	ld	s1,40(sp)
    800032a2:	7902                	ld	s2,32(sp)
    800032a4:	69e2                	ld	s3,24(sp)
    800032a6:	6a42                	ld	s4,16(sp)
    800032a8:	6aa2                	ld	s5,8(sp)
    800032aa:	6b02                	ld	s6,0(sp)
  printf("ialloc: no inodes\n");
    800032ac:	00004517          	auipc	a0,0x4
    800032b0:	18450513          	addi	a0,a0,388 # 80007430 <etext+0x430>
    800032b4:	a46fd0ef          	jal	800004fa <printf>
  return 0;
    800032b8:	4501                	li	a0,0
}
    800032ba:	70e2                	ld	ra,56(sp)
    800032bc:	7442                	ld	s0,48(sp)
    800032be:	6121                	addi	sp,sp,64
    800032c0:	8082                	ret
      memset(dip, 0, sizeof(*dip));
    800032c2:	04000613          	li	a2,64
    800032c6:	4581                	li	a1,0
    800032c8:	854e                	mv	a0,s3
    800032ca:	a2ffd0ef          	jal	80000cf8 <memset>
      dip->type = type;
    800032ce:	01699023          	sh	s6,0(s3)
      log_write(bp);   // mark it allocated on the disk
    800032d2:	8526                	mv	a0,s1
    800032d4:	47d000ef          	jal	80003f50 <log_write>
      brelse(bp);
    800032d8:	8526                	mv	a0,s1
    800032da:	b41ff0ef          	jal	80002e1a <brelse>
      return iget(dev, inum);
    800032de:	0009059b          	sext.w	a1,s2
    800032e2:	8556                	mv	a0,s5
    800032e4:	e55ff0ef          	jal	80003138 <iget>
    800032e8:	74a2                	ld	s1,40(sp)
    800032ea:	7902                	ld	s2,32(sp)
    800032ec:	69e2                	ld	s3,24(sp)
    800032ee:	6a42                	ld	s4,16(sp)
    800032f0:	6aa2                	ld	s5,8(sp)
    800032f2:	6b02                	ld	s6,0(sp)
    800032f4:	b7d9                	j	800032ba <ialloc+0x80>

00000000800032f6 <iupdate>:
{
    800032f6:	1101                	addi	sp,sp,-32
    800032f8:	ec06                	sd	ra,24(sp)
    800032fa:	e822                	sd	s0,16(sp)
    800032fc:	e426                	sd	s1,8(sp)
    800032fe:	e04a                	sd	s2,0(sp)
    80003300:	1000                	addi	s0,sp,32
    80003302:	84aa                	mv	s1,a0
  bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    80003304:	415c                	lw	a5,4(a0)
    80003306:	0047d79b          	srliw	a5,a5,0x4
    8000330a:	00025597          	auipc	a1,0x25
    8000330e:	14e5a583          	lw	a1,334(a1) # 80028458 <sb+0x18>
    80003312:	9dbd                	addw	a1,a1,a5
    80003314:	4108                	lw	a0,0(a0)
    80003316:	9fdff0ef          	jal	80002d12 <bread>
    8000331a:	892a                	mv	s2,a0
  dip = (struct dinode*)bp->data + ip->inum%IPB;
    8000331c:	05850793          	addi	a5,a0,88
    80003320:	40d8                	lw	a4,4(s1)
    80003322:	8b3d                	andi	a4,a4,15
    80003324:	071a                	slli	a4,a4,0x6
    80003326:	97ba                	add	a5,a5,a4
  dip->type = ip->type;
    80003328:	04449703          	lh	a4,68(s1)
    8000332c:	00e79023          	sh	a4,0(a5)
  dip->major = ip->major;
    80003330:	04649703          	lh	a4,70(s1)
    80003334:	00e79123          	sh	a4,2(a5)
  dip->minor = ip->minor;
    80003338:	04849703          	lh	a4,72(s1)
    8000333c:	00e79223          	sh	a4,4(a5)
  dip->nlink = ip->nlink;
    80003340:	04a49703          	lh	a4,74(s1)
    80003344:	00e79323          	sh	a4,6(a5)
  dip->size = ip->size;
    80003348:	44f8                	lw	a4,76(s1)
    8000334a:	c798                	sw	a4,8(a5)
  memmove(dip->addrs, ip->addrs, sizeof(ip->addrs));
    8000334c:	03400613          	li	a2,52
    80003350:	05048593          	addi	a1,s1,80
    80003354:	00c78513          	addi	a0,a5,12
    80003358:	a01fd0ef          	jal	80000d58 <memmove>
  log_write(bp);
    8000335c:	854a                	mv	a0,s2
    8000335e:	3f3000ef          	jal	80003f50 <log_write>
  brelse(bp);
    80003362:	854a                	mv	a0,s2
    80003364:	ab7ff0ef          	jal	80002e1a <brelse>
}
    80003368:	60e2                	ld	ra,24(sp)
    8000336a:	6442                	ld	s0,16(sp)
    8000336c:	64a2                	ld	s1,8(sp)
    8000336e:	6902                	ld	s2,0(sp)
    80003370:	6105                	addi	sp,sp,32
    80003372:	8082                	ret

0000000080003374 <idup>:
{ 
    80003374:	1101                	addi	sp,sp,-32
    80003376:	ec06                	sd	ra,24(sp)
    80003378:	e822                	sd	s0,16(sp)
    8000337a:	e426                	sd	s1,8(sp)
    8000337c:	1000                	addi	s0,sp,32
    8000337e:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003380:	00025517          	auipc	a0,0x25
    80003384:	0e050513          	addi	a0,a0,224 # 80028460 <itable>
    80003388:	8a1fd0ef          	jal	80000c28 <acquire>
  ip->ref++;
    8000338c:	449c                	lw	a5,8(s1)
    8000338e:	2785                	addiw	a5,a5,1
    80003390:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003392:	00025517          	auipc	a0,0x25
    80003396:	0ce50513          	addi	a0,a0,206 # 80028460 <itable>
    8000339a:	923fd0ef          	jal	80000cbc <release>
}
    8000339e:	8526                	mv	a0,s1
    800033a0:	60e2                	ld	ra,24(sp)
    800033a2:	6442                	ld	s0,16(sp)
    800033a4:	64a2                	ld	s1,8(sp)
    800033a6:	6105                	addi	sp,sp,32
    800033a8:	8082                	ret

00000000800033aa <ilock>:
{
    800033aa:	1101                	addi	sp,sp,-32
    800033ac:	ec06                	sd	ra,24(sp)
    800033ae:	e822                	sd	s0,16(sp)
    800033b0:	e426                	sd	s1,8(sp)
    800033b2:	1000                	addi	s0,sp,32
  if(ip == 0 || ip->ref < 1)
    800033b4:	cd19                	beqz	a0,800033d2 <ilock+0x28>
    800033b6:	84aa                	mv	s1,a0
    800033b8:	451c                	lw	a5,8(a0)
    800033ba:	00f05c63          	blez	a5,800033d2 <ilock+0x28>
  acquiresleep(&ip->lock);
    800033be:	0541                	addi	a0,a0,16
    800033c0:	48b000ef          	jal	8000404a <acquiresleep>
  if(ip->valid == 0){
    800033c4:	40bc                	lw	a5,64(s1)
    800033c6:	cf89                	beqz	a5,800033e0 <ilock+0x36>
}
    800033c8:	60e2                	ld	ra,24(sp)
    800033ca:	6442                	ld	s0,16(sp)
    800033cc:	64a2                	ld	s1,8(sp)
    800033ce:	6105                	addi	sp,sp,32
    800033d0:	8082                	ret
    800033d2:	e04a                	sd	s2,0(sp)
    panic("ilock");
    800033d4:	00004517          	auipc	a0,0x4
    800033d8:	07450513          	addi	a0,a0,116 # 80007448 <etext+0x448>
    800033dc:	c48fd0ef          	jal	80000824 <panic>
    800033e0:	e04a                	sd	s2,0(sp)
    bp = bread(ip->dev, IBLOCK(ip->inum, sb));
    800033e2:	40dc                	lw	a5,4(s1)
    800033e4:	0047d79b          	srliw	a5,a5,0x4
    800033e8:	00025597          	auipc	a1,0x25
    800033ec:	0705a583          	lw	a1,112(a1) # 80028458 <sb+0x18>
    800033f0:	9dbd                	addw	a1,a1,a5
    800033f2:	4088                	lw	a0,0(s1)
    800033f4:	91fff0ef          	jal	80002d12 <bread>
    800033f8:	892a                	mv	s2,a0
    dip = (struct dinode*)bp->data + ip->inum%IPB;
    800033fa:	05850593          	addi	a1,a0,88
    800033fe:	40dc                	lw	a5,4(s1)
    80003400:	8bbd                	andi	a5,a5,15
    80003402:	079a                	slli	a5,a5,0x6
    80003404:	95be                	add	a1,a1,a5
    ip->type = dip->type;
    80003406:	00059783          	lh	a5,0(a1)
    8000340a:	04f49223          	sh	a5,68(s1)
    ip->major = dip->major;
    8000340e:	00259783          	lh	a5,2(a1)
    80003412:	04f49323          	sh	a5,70(s1)
    ip->minor = dip->minor;
    80003416:	00459783          	lh	a5,4(a1)
    8000341a:	04f49423          	sh	a5,72(s1)
    ip->nlink = dip->nlink;
    8000341e:	00659783          	lh	a5,6(a1)
    80003422:	04f49523          	sh	a5,74(s1)
    ip->size = dip->size;
    80003426:	459c                	lw	a5,8(a1)
    80003428:	c4fc                	sw	a5,76(s1)
    memmove(ip->addrs, dip->addrs, sizeof(ip->addrs));
    8000342a:	03400613          	li	a2,52
    8000342e:	05b1                	addi	a1,a1,12
    80003430:	05048513          	addi	a0,s1,80
    80003434:	925fd0ef          	jal	80000d58 <memmove>
    brelse(bp);
    80003438:	854a                	mv	a0,s2
    8000343a:	9e1ff0ef          	jal	80002e1a <brelse>
    ip->valid = 1;
    8000343e:	4785                	li	a5,1
    80003440:	c0bc                	sw	a5,64(s1)
    if(ip->type == 0)
    80003442:	04449783          	lh	a5,68(s1)
    80003446:	c399                	beqz	a5,8000344c <ilock+0xa2>
    80003448:	6902                	ld	s2,0(sp)
    8000344a:	bfbd                	j	800033c8 <ilock+0x1e>
      panic("ilock: no type");
    8000344c:	00004517          	auipc	a0,0x4
    80003450:	00450513          	addi	a0,a0,4 # 80007450 <etext+0x450>
    80003454:	bd0fd0ef          	jal	80000824 <panic>

0000000080003458 <iunlock>:
{
    80003458:	1101                	addi	sp,sp,-32
    8000345a:	ec06                	sd	ra,24(sp)
    8000345c:	e822                	sd	s0,16(sp)
    8000345e:	e426                	sd	s1,8(sp)
    80003460:	e04a                	sd	s2,0(sp)
    80003462:	1000                	addi	s0,sp,32
  if(ip == 0 || !holdingsleep(&ip->lock) || ip->ref < 1)
    80003464:	c505                	beqz	a0,8000348c <iunlock+0x34>
    80003466:	84aa                	mv	s1,a0
    80003468:	01050913          	addi	s2,a0,16
    8000346c:	854a                	mv	a0,s2
    8000346e:	45b000ef          	jal	800040c8 <holdingsleep>
    80003472:	cd09                	beqz	a0,8000348c <iunlock+0x34>
    80003474:	449c                	lw	a5,8(s1)
    80003476:	00f05b63          	blez	a5,8000348c <iunlock+0x34>
  releasesleep(&ip->lock);
    8000347a:	854a                	mv	a0,s2
    8000347c:	415000ef          	jal	80004090 <releasesleep>
}
    80003480:	60e2                	ld	ra,24(sp)
    80003482:	6442                	ld	s0,16(sp)
    80003484:	64a2                	ld	s1,8(sp)
    80003486:	6902                	ld	s2,0(sp)
    80003488:	6105                	addi	sp,sp,32
    8000348a:	8082                	ret
    panic("iunlock");
    8000348c:	00004517          	auipc	a0,0x4
    80003490:	fd450513          	addi	a0,a0,-44 # 80007460 <etext+0x460>
    80003494:	b90fd0ef          	jal	80000824 <panic>

0000000080003498 <itrunc>:

// Truncate inode (discard contents).
// Caller must hold ip->lock.
void
itrunc(struct inode *ip)
{
    80003498:	7179                	addi	sp,sp,-48
    8000349a:	f406                	sd	ra,40(sp)
    8000349c:	f022                	sd	s0,32(sp)
    8000349e:	ec26                	sd	s1,24(sp)
    800034a0:	e84a                	sd	s2,16(sp)
    800034a2:	e44e                	sd	s3,8(sp)
    800034a4:	1800                	addi	s0,sp,48
    800034a6:	89aa                	mv	s3,a0
  int i, j;
  struct buf *bp;
  uint *a;

  for(i = 0; i < NDIRECT; i++){
    800034a8:	05050493          	addi	s1,a0,80
    800034ac:	08050913          	addi	s2,a0,128
    800034b0:	a021                	j	800034b8 <itrunc+0x20>
    800034b2:	0491                	addi	s1,s1,4
    800034b4:	01248b63          	beq	s1,s2,800034ca <itrunc+0x32>
    if(ip->addrs[i]){
    800034b8:	408c                	lw	a1,0(s1)
    800034ba:	dde5                	beqz	a1,800034b2 <itrunc+0x1a>
      bfree(ip->dev, ip->addrs[i]);
    800034bc:	0009a503          	lw	a0,0(s3)
    800034c0:	a47ff0ef          	jal	80002f06 <bfree>
      ip->addrs[i] = 0;
    800034c4:	0004a023          	sw	zero,0(s1)
    800034c8:	b7ed                	j	800034b2 <itrunc+0x1a>
    }
  }

  if(ip->addrs[NDIRECT]){
    800034ca:	0809a583          	lw	a1,128(s3)
    800034ce:	ed89                	bnez	a1,800034e8 <itrunc+0x50>
    brelse(bp);
    bfree(ip->dev, ip->addrs[NDIRECT]);
    ip->addrs[NDIRECT] = 0;
  }

  ip->size = 0;
    800034d0:	0409a623          	sw	zero,76(s3)
  iupdate(ip);
    800034d4:	854e                	mv	a0,s3
    800034d6:	e21ff0ef          	jal	800032f6 <iupdate>
}
    800034da:	70a2                	ld	ra,40(sp)
    800034dc:	7402                	ld	s0,32(sp)
    800034de:	64e2                	ld	s1,24(sp)
    800034e0:	6942                	ld	s2,16(sp)
    800034e2:	69a2                	ld	s3,8(sp)
    800034e4:	6145                	addi	sp,sp,48
    800034e6:	8082                	ret
    800034e8:	e052                	sd	s4,0(sp)
    bp = bread(ip->dev, ip->addrs[NDIRECT]);
    800034ea:	0009a503          	lw	a0,0(s3)
    800034ee:	825ff0ef          	jal	80002d12 <bread>
    800034f2:	8a2a                	mv	s4,a0
    for(j = 0; j < NINDIRECT; j++){
    800034f4:	05850493          	addi	s1,a0,88
    800034f8:	45850913          	addi	s2,a0,1112
    800034fc:	a021                	j	80003504 <itrunc+0x6c>
    800034fe:	0491                	addi	s1,s1,4
    80003500:	01248963          	beq	s1,s2,80003512 <itrunc+0x7a>
      if(a[j])
    80003504:	408c                	lw	a1,0(s1)
    80003506:	dde5                	beqz	a1,800034fe <itrunc+0x66>
        bfree(ip->dev, a[j]);
    80003508:	0009a503          	lw	a0,0(s3)
    8000350c:	9fbff0ef          	jal	80002f06 <bfree>
    80003510:	b7fd                	j	800034fe <itrunc+0x66>
    brelse(bp);
    80003512:	8552                	mv	a0,s4
    80003514:	907ff0ef          	jal	80002e1a <brelse>
    bfree(ip->dev, ip->addrs[NDIRECT]);
    80003518:	0809a583          	lw	a1,128(s3)
    8000351c:	0009a503          	lw	a0,0(s3)
    80003520:	9e7ff0ef          	jal	80002f06 <bfree>
    ip->addrs[NDIRECT] = 0;
    80003524:	0809a023          	sw	zero,128(s3)
    80003528:	6a02                	ld	s4,0(sp)
    8000352a:	b75d                	j	800034d0 <itrunc+0x38>

000000008000352c <iput>:
{
    8000352c:	1101                	addi	sp,sp,-32
    8000352e:	ec06                	sd	ra,24(sp)
    80003530:	e822                	sd	s0,16(sp)
    80003532:	e426                	sd	s1,8(sp)
    80003534:	1000                	addi	s0,sp,32
    80003536:	84aa                	mv	s1,a0
  acquire(&itable.lock);
    80003538:	00025517          	auipc	a0,0x25
    8000353c:	f2850513          	addi	a0,a0,-216 # 80028460 <itable>
    80003540:	ee8fd0ef          	jal	80000c28 <acquire>
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003544:	4498                	lw	a4,8(s1)
    80003546:	4785                	li	a5,1
    80003548:	02f70063          	beq	a4,a5,80003568 <iput+0x3c>
  ip->ref--;
    8000354c:	449c                	lw	a5,8(s1)
    8000354e:	37fd                	addiw	a5,a5,-1
    80003550:	c49c                	sw	a5,8(s1)
  release(&itable.lock);
    80003552:	00025517          	auipc	a0,0x25
    80003556:	f0e50513          	addi	a0,a0,-242 # 80028460 <itable>
    8000355a:	f62fd0ef          	jal	80000cbc <release>
}
    8000355e:	60e2                	ld	ra,24(sp)
    80003560:	6442                	ld	s0,16(sp)
    80003562:	64a2                	ld	s1,8(sp)
    80003564:	6105                	addi	sp,sp,32
    80003566:	8082                	ret
  if(ip->ref == 1 && ip->valid && ip->nlink == 0){
    80003568:	40bc                	lw	a5,64(s1)
    8000356a:	d3ed                	beqz	a5,8000354c <iput+0x20>
    8000356c:	04a49783          	lh	a5,74(s1)
    80003570:	fff1                	bnez	a5,8000354c <iput+0x20>
    80003572:	e04a                	sd	s2,0(sp)
    acquiresleep(&ip->lock);
    80003574:	01048793          	addi	a5,s1,16
    80003578:	893e                	mv	s2,a5
    8000357a:	853e                	mv	a0,a5
    8000357c:	2cf000ef          	jal	8000404a <acquiresleep>
    release(&itable.lock);
    80003580:	00025517          	auipc	a0,0x25
    80003584:	ee050513          	addi	a0,a0,-288 # 80028460 <itable>
    80003588:	f34fd0ef          	jal	80000cbc <release>
    itrunc(ip);
    8000358c:	8526                	mv	a0,s1
    8000358e:	f0bff0ef          	jal	80003498 <itrunc>
    ip->type = 0;
    80003592:	04049223          	sh	zero,68(s1)
    iupdate(ip);
    80003596:	8526                	mv	a0,s1
    80003598:	d5fff0ef          	jal	800032f6 <iupdate>
    ip->valid = 0;
    8000359c:	0404a023          	sw	zero,64(s1)
    releasesleep(&ip->lock);
    800035a0:	854a                	mv	a0,s2
    800035a2:	2ef000ef          	jal	80004090 <releasesleep>
    acquire(&itable.lock);
    800035a6:	00025517          	auipc	a0,0x25
    800035aa:	eba50513          	addi	a0,a0,-326 # 80028460 <itable>
    800035ae:	e7afd0ef          	jal	80000c28 <acquire>
    800035b2:	6902                	ld	s2,0(sp)
    800035b4:	bf61                	j	8000354c <iput+0x20>

00000000800035b6 <iunlockput>:
{
    800035b6:	1101                	addi	sp,sp,-32
    800035b8:	ec06                	sd	ra,24(sp)
    800035ba:	e822                	sd	s0,16(sp)
    800035bc:	e426                	sd	s1,8(sp)
    800035be:	1000                	addi	s0,sp,32
    800035c0:	84aa                	mv	s1,a0
  iunlock(ip);
    800035c2:	e97ff0ef          	jal	80003458 <iunlock>
  iput(ip);
    800035c6:	8526                	mv	a0,s1
    800035c8:	f65ff0ef          	jal	8000352c <iput>
}
    800035cc:	60e2                	ld	ra,24(sp)
    800035ce:	6442                	ld	s0,16(sp)
    800035d0:	64a2                	ld	s1,8(sp)
    800035d2:	6105                	addi	sp,sp,32
    800035d4:	8082                	ret

00000000800035d6 <ireclaim>:
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035d6:	00025717          	auipc	a4,0x25
    800035da:	e7672703          	lw	a4,-394(a4) # 8002844c <sb+0xc>
    800035de:	4785                	li	a5,1
    800035e0:	0ae7fe63          	bgeu	a5,a4,8000369c <ireclaim+0xc6>
{
    800035e4:	7139                	addi	sp,sp,-64
    800035e6:	fc06                	sd	ra,56(sp)
    800035e8:	f822                	sd	s0,48(sp)
    800035ea:	f426                	sd	s1,40(sp)
    800035ec:	f04a                	sd	s2,32(sp)
    800035ee:	ec4e                	sd	s3,24(sp)
    800035f0:	e852                	sd	s4,16(sp)
    800035f2:	e456                	sd	s5,8(sp)
    800035f4:	e05a                	sd	s6,0(sp)
    800035f6:	0080                	addi	s0,sp,64
    800035f8:	8aaa                	mv	s5,a0
  for (int inum = 1; inum < sb.ninodes; inum++) {
    800035fa:	84be                	mv	s1,a5
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    800035fc:	00025a17          	auipc	s4,0x25
    80003600:	e44a0a13          	addi	s4,s4,-444 # 80028440 <sb>
      printf("ireclaim: orphaned inode %d\n", inum);
    80003604:	00004b17          	auipc	s6,0x4
    80003608:	e64b0b13          	addi	s6,s6,-412 # 80007468 <etext+0x468>
    8000360c:	a099                	j	80003652 <ireclaim+0x7c>
    8000360e:	85ce                	mv	a1,s3
    80003610:	855a                	mv	a0,s6
    80003612:	ee9fc0ef          	jal	800004fa <printf>
      ip = iget(dev, inum);
    80003616:	85ce                	mv	a1,s3
    80003618:	8556                	mv	a0,s5
    8000361a:	b1fff0ef          	jal	80003138 <iget>
    8000361e:	89aa                	mv	s3,a0
    brelse(bp);
    80003620:	854a                	mv	a0,s2
    80003622:	ff8ff0ef          	jal	80002e1a <brelse>
    if (ip) {
    80003626:	00098f63          	beqz	s3,80003644 <ireclaim+0x6e>
      begin_op();
    8000362a:	78c000ef          	jal	80003db6 <begin_op>
      ilock(ip);
    8000362e:	854e                	mv	a0,s3
    80003630:	d7bff0ef          	jal	800033aa <ilock>
      iunlock(ip);
    80003634:	854e                	mv	a0,s3
    80003636:	e23ff0ef          	jal	80003458 <iunlock>
      iput(ip);
    8000363a:	854e                	mv	a0,s3
    8000363c:	ef1ff0ef          	jal	8000352c <iput>
      end_op();
    80003640:	7e6000ef          	jal	80003e26 <end_op>
  for (int inum = 1; inum < sb.ninodes; inum++) {
    80003644:	0485                	addi	s1,s1,1
    80003646:	00ca2703          	lw	a4,12(s4)
    8000364a:	0004879b          	sext.w	a5,s1
    8000364e:	02e7fd63          	bgeu	a5,a4,80003688 <ireclaim+0xb2>
    80003652:	0004899b          	sext.w	s3,s1
    struct buf *bp = bread(dev, IBLOCK(inum, sb));
    80003656:	0044d593          	srli	a1,s1,0x4
    8000365a:	018a2783          	lw	a5,24(s4)
    8000365e:	9dbd                	addw	a1,a1,a5
    80003660:	8556                	mv	a0,s5
    80003662:	eb0ff0ef          	jal	80002d12 <bread>
    80003666:	892a                	mv	s2,a0
    struct dinode *dip = (struct dinode *)bp->data + inum % IPB;
    80003668:	05850793          	addi	a5,a0,88
    8000366c:	00f9f713          	andi	a4,s3,15
    80003670:	071a                	slli	a4,a4,0x6
    80003672:	97ba                	add	a5,a5,a4
    if (dip->type != 0 && dip->nlink == 0) {  // is an orphaned inode
    80003674:	00079703          	lh	a4,0(a5)
    80003678:	c701                	beqz	a4,80003680 <ireclaim+0xaa>
    8000367a:	00679783          	lh	a5,6(a5)
    8000367e:	dbc1                	beqz	a5,8000360e <ireclaim+0x38>
    brelse(bp);
    80003680:	854a                	mv	a0,s2
    80003682:	f98ff0ef          	jal	80002e1a <brelse>
    if (ip) {
    80003686:	bf7d                	j	80003644 <ireclaim+0x6e>
}
    80003688:	70e2                	ld	ra,56(sp)
    8000368a:	7442                	ld	s0,48(sp)
    8000368c:	74a2                	ld	s1,40(sp)
    8000368e:	7902                	ld	s2,32(sp)
    80003690:	69e2                	ld	s3,24(sp)
    80003692:	6a42                	ld	s4,16(sp)
    80003694:	6aa2                	ld	s5,8(sp)
    80003696:	6b02                	ld	s6,0(sp)
    80003698:	6121                	addi	sp,sp,64
    8000369a:	8082                	ret
    8000369c:	8082                	ret

000000008000369e <fsinit>:
fsinit(int dev) {
    8000369e:	1101                	addi	sp,sp,-32
    800036a0:	ec06                	sd	ra,24(sp)
    800036a2:	e822                	sd	s0,16(sp)
    800036a4:	e426                	sd	s1,8(sp)
    800036a6:	e04a                	sd	s2,0(sp)
    800036a8:	1000                	addi	s0,sp,32
    800036aa:	892a                	mv	s2,a0
  bp = bread(dev, 1);
    800036ac:	4585                	li	a1,1
    800036ae:	e64ff0ef          	jal	80002d12 <bread>
    800036b2:	84aa                	mv	s1,a0
  memmove(sb, bp->data, sizeof(*sb));
    800036b4:	02000613          	li	a2,32
    800036b8:	05850593          	addi	a1,a0,88
    800036bc:	00025517          	auipc	a0,0x25
    800036c0:	d8450513          	addi	a0,a0,-636 # 80028440 <sb>
    800036c4:	e94fd0ef          	jal	80000d58 <memmove>
  brelse(bp);
    800036c8:	8526                	mv	a0,s1
    800036ca:	f50ff0ef          	jal	80002e1a <brelse>
  if(sb.magic != FSMAGIC)
    800036ce:	00025717          	auipc	a4,0x25
    800036d2:	d7272703          	lw	a4,-654(a4) # 80028440 <sb>
    800036d6:	102037b7          	lui	a5,0x10203
    800036da:	04078793          	addi	a5,a5,64 # 10203040 <_entry-0x6fdfcfc0>
    800036de:	02f71263          	bne	a4,a5,80003702 <fsinit+0x64>
  initlog(dev, &sb);
    800036e2:	00025597          	auipc	a1,0x25
    800036e6:	d5e58593          	addi	a1,a1,-674 # 80028440 <sb>
    800036ea:	854a                	mv	a0,s2
    800036ec:	648000ef          	jal	80003d34 <initlog>
  ireclaim(dev);
    800036f0:	854a                	mv	a0,s2
    800036f2:	ee5ff0ef          	jal	800035d6 <ireclaim>
}
    800036f6:	60e2                	ld	ra,24(sp)
    800036f8:	6442                	ld	s0,16(sp)
    800036fa:	64a2                	ld	s1,8(sp)
    800036fc:	6902                	ld	s2,0(sp)
    800036fe:	6105                	addi	sp,sp,32
    80003700:	8082                	ret
    panic("invalid file system");
    80003702:	00004517          	auipc	a0,0x4
    80003706:	d8650513          	addi	a0,a0,-634 # 80007488 <etext+0x488>
    8000370a:	91afd0ef          	jal	80000824 <panic>

000000008000370e <stati>:

// Copy stat information from inode.
// Caller must hold ip->lock.
void
stati(struct inode *ip, struct stat *st)
{
    8000370e:	1141                	addi	sp,sp,-16
    80003710:	e406                	sd	ra,8(sp)
    80003712:	e022                	sd	s0,0(sp)
    80003714:	0800                	addi	s0,sp,16
  st->dev = ip->dev;
    80003716:	411c                	lw	a5,0(a0)
    80003718:	c19c                	sw	a5,0(a1)
  st->ino = ip->inum;
    8000371a:	415c                	lw	a5,4(a0)
    8000371c:	c1dc                	sw	a5,4(a1)
  st->type = ip->type;
    8000371e:	04451783          	lh	a5,68(a0)
    80003722:	00f59423          	sh	a5,8(a1)
  st->nlink = ip->nlink;
    80003726:	04a51783          	lh	a5,74(a0)
    8000372a:	00f59523          	sh	a5,10(a1)
  st->size = ip->size;
    8000372e:	04c56783          	lwu	a5,76(a0)
    80003732:	e99c                	sd	a5,16(a1)
}
    80003734:	60a2                	ld	ra,8(sp)
    80003736:	6402                	ld	s0,0(sp)
    80003738:	0141                	addi	sp,sp,16
    8000373a:	8082                	ret

000000008000373c <readi>:
readi(struct inode *ip, int user_dst, uint64 dst, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000373c:	457c                	lw	a5,76(a0)
    8000373e:	0ed7e663          	bltu	a5,a3,8000382a <readi+0xee>
{
    80003742:	7159                	addi	sp,sp,-112
    80003744:	f486                	sd	ra,104(sp)
    80003746:	f0a2                	sd	s0,96(sp)
    80003748:	eca6                	sd	s1,88(sp)
    8000374a:	e0d2                	sd	s4,64(sp)
    8000374c:	fc56                	sd	s5,56(sp)
    8000374e:	f85a                	sd	s6,48(sp)
    80003750:	f45e                	sd	s7,40(sp)
    80003752:	1880                	addi	s0,sp,112
    80003754:	8b2a                	mv	s6,a0
    80003756:	8bae                	mv	s7,a1
    80003758:	8a32                	mv	s4,a2
    8000375a:	84b6                	mv	s1,a3
    8000375c:	8aba                	mv	s5,a4
  if(off > ip->size || off + n < off)
    8000375e:	9f35                	addw	a4,a4,a3
    return 0;
    80003760:	4501                	li	a0,0
  if(off > ip->size || off + n < off)
    80003762:	0ad76b63          	bltu	a4,a3,80003818 <readi+0xdc>
    80003766:	e4ce                	sd	s3,72(sp)
  if(off + n > ip->size)
    80003768:	00e7f463          	bgeu	a5,a4,80003770 <readi+0x34>
    n = ip->size - off;
    8000376c:	40d78abb          	subw	s5,a5,a3

  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003770:	080a8b63          	beqz	s5,80003806 <readi+0xca>
    80003774:	e8ca                	sd	s2,80(sp)
    80003776:	f062                	sd	s8,32(sp)
    80003778:	ec66                	sd	s9,24(sp)
    8000377a:	e86a                	sd	s10,16(sp)
    8000377c:	e46e                	sd	s11,8(sp)
    8000377e:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003780:	40000c93          	li	s9,1024
    if(either_copyout(user_dst, dst, bp->data + (off % BSIZE), m) == -1) {
    80003784:	5c7d                	li	s8,-1
    80003786:	a80d                	j	800037b8 <readi+0x7c>
    80003788:	020d1d93          	slli	s11,s10,0x20
    8000378c:	020ddd93          	srli	s11,s11,0x20
    80003790:	05890613          	addi	a2,s2,88
    80003794:	86ee                	mv	a3,s11
    80003796:	963e                	add	a2,a2,a5
    80003798:	85d2                	mv	a1,s4
    8000379a:	855e                	mv	a0,s7
    8000379c:	c89fe0ef          	jal	80002424 <either_copyout>
    800037a0:	05850363          	beq	a0,s8,800037e6 <readi+0xaa>
      brelse(bp);
      tot = -1;
      break;
    }
    brelse(bp);
    800037a4:	854a                	mv	a0,s2
    800037a6:	e74ff0ef          	jal	80002e1a <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    800037aa:	013d09bb          	addw	s3,s10,s3
    800037ae:	009d04bb          	addw	s1,s10,s1
    800037b2:	9a6e                	add	s4,s4,s11
    800037b4:	0559f363          	bgeu	s3,s5,800037fa <readi+0xbe>
    uint addr = bmap(ip, off/BSIZE);
    800037b8:	00a4d59b          	srliw	a1,s1,0xa
    800037bc:	855a                	mv	a0,s6
    800037be:	8bbff0ef          	jal	80003078 <bmap>
    800037c2:	85aa                	mv	a1,a0
    if(addr == 0)
    800037c4:	c139                	beqz	a0,8000380a <readi+0xce>
    bp = bread(ip->dev, addr);
    800037c6:	000b2503          	lw	a0,0(s6)
    800037ca:	d48ff0ef          	jal	80002d12 <bread>
    800037ce:	892a                	mv	s2,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800037d0:	3ff4f793          	andi	a5,s1,1023
    800037d4:	40fc873b          	subw	a4,s9,a5
    800037d8:	413a86bb          	subw	a3,s5,s3
    800037dc:	8d3a                	mv	s10,a4
    800037de:	fae6f5e3          	bgeu	a3,a4,80003788 <readi+0x4c>
    800037e2:	8d36                	mv	s10,a3
    800037e4:	b755                	j	80003788 <readi+0x4c>
      brelse(bp);
    800037e6:	854a                	mv	a0,s2
    800037e8:	e32ff0ef          	jal	80002e1a <brelse>
      tot = -1;
    800037ec:	59fd                	li	s3,-1
      break;
    800037ee:	6946                	ld	s2,80(sp)
    800037f0:	7c02                	ld	s8,32(sp)
    800037f2:	6ce2                	ld	s9,24(sp)
    800037f4:	6d42                	ld	s10,16(sp)
    800037f6:	6da2                	ld	s11,8(sp)
    800037f8:	a831                	j	80003814 <readi+0xd8>
    800037fa:	6946                	ld	s2,80(sp)
    800037fc:	7c02                	ld	s8,32(sp)
    800037fe:	6ce2                	ld	s9,24(sp)
    80003800:	6d42                	ld	s10,16(sp)
    80003802:	6da2                	ld	s11,8(sp)
    80003804:	a801                	j	80003814 <readi+0xd8>
  for(tot=0; tot<n; tot+=m, off+=m, dst+=m){
    80003806:	89d6                	mv	s3,s5
    80003808:	a031                	j	80003814 <readi+0xd8>
    8000380a:	6946                	ld	s2,80(sp)
    8000380c:	7c02                	ld	s8,32(sp)
    8000380e:	6ce2                	ld	s9,24(sp)
    80003810:	6d42                	ld	s10,16(sp)
    80003812:	6da2                	ld	s11,8(sp)
  }
  return tot;
    80003814:	854e                	mv	a0,s3
    80003816:	69a6                	ld	s3,72(sp)
}
    80003818:	70a6                	ld	ra,104(sp)
    8000381a:	7406                	ld	s0,96(sp)
    8000381c:	64e6                	ld	s1,88(sp)
    8000381e:	6a06                	ld	s4,64(sp)
    80003820:	7ae2                	ld	s5,56(sp)
    80003822:	7b42                	ld	s6,48(sp)
    80003824:	7ba2                	ld	s7,40(sp)
    80003826:	6165                	addi	sp,sp,112
    80003828:	8082                	ret
    return 0;
    8000382a:	4501                	li	a0,0
}
    8000382c:	8082                	ret

000000008000382e <writei>:
writei(struct inode *ip, int user_src, uint64 src, uint off, uint n)
{
  uint tot, m;
  struct buf *bp;

  if(off > ip->size || off + n < off)
    8000382e:	457c                	lw	a5,76(a0)
    80003830:	0ed7eb63          	bltu	a5,a3,80003926 <writei+0xf8>
{
    80003834:	7159                	addi	sp,sp,-112
    80003836:	f486                	sd	ra,104(sp)
    80003838:	f0a2                	sd	s0,96(sp)
    8000383a:	e8ca                	sd	s2,80(sp)
    8000383c:	e0d2                	sd	s4,64(sp)
    8000383e:	fc56                	sd	s5,56(sp)
    80003840:	f85a                	sd	s6,48(sp)
    80003842:	f45e                	sd	s7,40(sp)
    80003844:	1880                	addi	s0,sp,112
    80003846:	8aaa                	mv	s5,a0
    80003848:	8bae                	mv	s7,a1
    8000384a:	8a32                	mv	s4,a2
    8000384c:	8936                	mv	s2,a3
    8000384e:	8b3a                	mv	s6,a4
  if(off > ip->size || off + n < off)
    80003850:	00e687bb          	addw	a5,a3,a4
    return -1;
  if(off + n > MAXFILE*BSIZE)
    80003854:	00043737          	lui	a4,0x43
    80003858:	0cf76963          	bltu	a4,a5,8000392a <writei+0xfc>
    8000385c:	0cd7e763          	bltu	a5,a3,8000392a <writei+0xfc>
    80003860:	e4ce                	sd	s3,72(sp)
    return -1;

  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003862:	0a0b0a63          	beqz	s6,80003916 <writei+0xe8>
    80003866:	eca6                	sd	s1,88(sp)
    80003868:	f062                	sd	s8,32(sp)
    8000386a:	ec66                	sd	s9,24(sp)
    8000386c:	e86a                	sd	s10,16(sp)
    8000386e:	e46e                	sd	s11,8(sp)
    80003870:	4981                	li	s3,0
    uint addr = bmap(ip, off/BSIZE);
    if(addr == 0)
      break;
    bp = bread(ip->dev, addr);
    m = min(n - tot, BSIZE - off%BSIZE);
    80003872:	40000c93          	li	s9,1024
    if(either_copyin(bp->data + (off % BSIZE), user_src, src, m) == -1) {
    80003876:	5c7d                	li	s8,-1
    80003878:	a825                	j	800038b0 <writei+0x82>
    8000387a:	020d1d93          	slli	s11,s10,0x20
    8000387e:	020ddd93          	srli	s11,s11,0x20
    80003882:	05848513          	addi	a0,s1,88
    80003886:	86ee                	mv	a3,s11
    80003888:	8652                	mv	a2,s4
    8000388a:	85de                	mv	a1,s7
    8000388c:	953e                	add	a0,a0,a5
    8000388e:	be1fe0ef          	jal	8000246e <either_copyin>
    80003892:	05850663          	beq	a0,s8,800038de <writei+0xb0>
      brelse(bp);
      break;
    }
    log_write(bp);
    80003896:	8526                	mv	a0,s1
    80003898:	6b8000ef          	jal	80003f50 <log_write>
    brelse(bp);
    8000389c:	8526                	mv	a0,s1
    8000389e:	d7cff0ef          	jal	80002e1a <brelse>
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    800038a2:	013d09bb          	addw	s3,s10,s3
    800038a6:	012d093b          	addw	s2,s10,s2
    800038aa:	9a6e                	add	s4,s4,s11
    800038ac:	0369fc63          	bgeu	s3,s6,800038e4 <writei+0xb6>
    uint addr = bmap(ip, off/BSIZE);
    800038b0:	00a9559b          	srliw	a1,s2,0xa
    800038b4:	8556                	mv	a0,s5
    800038b6:	fc2ff0ef          	jal	80003078 <bmap>
    800038ba:	85aa                	mv	a1,a0
    if(addr == 0)
    800038bc:	c505                	beqz	a0,800038e4 <writei+0xb6>
    bp = bread(ip->dev, addr);
    800038be:	000aa503          	lw	a0,0(s5)
    800038c2:	c50ff0ef          	jal	80002d12 <bread>
    800038c6:	84aa                	mv	s1,a0
    m = min(n - tot, BSIZE - off%BSIZE);
    800038c8:	3ff97793          	andi	a5,s2,1023
    800038cc:	40fc873b          	subw	a4,s9,a5
    800038d0:	413b06bb          	subw	a3,s6,s3
    800038d4:	8d3a                	mv	s10,a4
    800038d6:	fae6f2e3          	bgeu	a3,a4,8000387a <writei+0x4c>
    800038da:	8d36                	mv	s10,a3
    800038dc:	bf79                	j	8000387a <writei+0x4c>
      brelse(bp);
    800038de:	8526                	mv	a0,s1
    800038e0:	d3aff0ef          	jal	80002e1a <brelse>
  }

  if(off > ip->size)
    800038e4:	04caa783          	lw	a5,76(s5)
    800038e8:	0327f963          	bgeu	a5,s2,8000391a <writei+0xec>
    ip->size = off;
    800038ec:	052aa623          	sw	s2,76(s5)
    800038f0:	64e6                	ld	s1,88(sp)
    800038f2:	7c02                	ld	s8,32(sp)
    800038f4:	6ce2                	ld	s9,24(sp)
    800038f6:	6d42                	ld	s10,16(sp)
    800038f8:	6da2                	ld	s11,8(sp)

  // write the i-node back to disk even if the size didn't change
  // because the loop above might have called bmap() and added a new
  // block to ip->addrs[].
  iupdate(ip);
    800038fa:	8556                	mv	a0,s5
    800038fc:	9fbff0ef          	jal	800032f6 <iupdate>

  return tot;
    80003900:	854e                	mv	a0,s3
    80003902:	69a6                	ld	s3,72(sp)
}
    80003904:	70a6                	ld	ra,104(sp)
    80003906:	7406                	ld	s0,96(sp)
    80003908:	6946                	ld	s2,80(sp)
    8000390a:	6a06                	ld	s4,64(sp)
    8000390c:	7ae2                	ld	s5,56(sp)
    8000390e:	7b42                	ld	s6,48(sp)
    80003910:	7ba2                	ld	s7,40(sp)
    80003912:	6165                	addi	sp,sp,112
    80003914:	8082                	ret
  for(tot=0; tot<n; tot+=m, off+=m, src+=m){
    80003916:	89da                	mv	s3,s6
    80003918:	b7cd                	j	800038fa <writei+0xcc>
    8000391a:	64e6                	ld	s1,88(sp)
    8000391c:	7c02                	ld	s8,32(sp)
    8000391e:	6ce2                	ld	s9,24(sp)
    80003920:	6d42                	ld	s10,16(sp)
    80003922:	6da2                	ld	s11,8(sp)
    80003924:	bfd9                	j	800038fa <writei+0xcc>
    return -1;
    80003926:	557d                	li	a0,-1
}
    80003928:	8082                	ret
    return -1;
    8000392a:	557d                	li	a0,-1
    8000392c:	bfe1                	j	80003904 <writei+0xd6>

000000008000392e <namecmp>:

// Directories

int
namecmp(const char *s, const char *t)
{
    8000392e:	1141                	addi	sp,sp,-16
    80003930:	e406                	sd	ra,8(sp)
    80003932:	e022                	sd	s0,0(sp)
    80003934:	0800                	addi	s0,sp,16
  return strncmp(s, t, DIRSIZ);
    80003936:	4639                	li	a2,14
    80003938:	c94fd0ef          	jal	80000dcc <strncmp>
}
    8000393c:	60a2                	ld	ra,8(sp)
    8000393e:	6402                	ld	s0,0(sp)
    80003940:	0141                	addi	sp,sp,16
    80003942:	8082                	ret

0000000080003944 <dirlookup>:

// Look for a directory entry in a directory.
// If found, set *poff to byte offset of entry.
struct inode*
dirlookup(struct inode *dp, char *name, uint *poff)
{
    80003944:	711d                	addi	sp,sp,-96
    80003946:	ec86                	sd	ra,88(sp)
    80003948:	e8a2                	sd	s0,80(sp)
    8000394a:	e4a6                	sd	s1,72(sp)
    8000394c:	e0ca                	sd	s2,64(sp)
    8000394e:	fc4e                	sd	s3,56(sp)
    80003950:	f852                	sd	s4,48(sp)
    80003952:	f456                	sd	s5,40(sp)
    80003954:	f05a                	sd	s6,32(sp)
    80003956:	ec5e                	sd	s7,24(sp)
    80003958:	1080                	addi	s0,sp,96
  uint off, inum;
  struct dirent de;

  if(dp->type != T_DIR)
    8000395a:	04451703          	lh	a4,68(a0)
    8000395e:	4785                	li	a5,1
    80003960:	00f71f63          	bne	a4,a5,8000397e <dirlookup+0x3a>
    80003964:	892a                	mv	s2,a0
    80003966:	8aae                	mv	s5,a1
    80003968:	8bb2                	mv	s7,a2
    panic("dirlookup not DIR");

  for(off = 0; off < dp->size; off += sizeof(de)){
    8000396a:	457c                	lw	a5,76(a0)
    8000396c:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    8000396e:	fa040a13          	addi	s4,s0,-96
    80003972:	49c1                	li	s3,16
      panic("dirlookup read");
    if(de.inum == 0)
      continue;
    if(namecmp(name, de.name) == 0){
    80003974:	fa240b13          	addi	s6,s0,-94
      inum = de.inum;
      return iget(dp->dev, inum);
    }
  }

  return 0;
    80003978:	4501                	li	a0,0
  for(off = 0; off < dp->size; off += sizeof(de)){
    8000397a:	e39d                	bnez	a5,800039a0 <dirlookup+0x5c>
    8000397c:	a8b9                	j	800039da <dirlookup+0x96>
    panic("dirlookup not DIR");
    8000397e:	00004517          	auipc	a0,0x4
    80003982:	b2250513          	addi	a0,a0,-1246 # 800074a0 <etext+0x4a0>
    80003986:	e9ffc0ef          	jal	80000824 <panic>
      panic("dirlookup read");
    8000398a:	00004517          	auipc	a0,0x4
    8000398e:	b2e50513          	addi	a0,a0,-1234 # 800074b8 <etext+0x4b8>
    80003992:	e93fc0ef          	jal	80000824 <panic>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003996:	24c1                	addiw	s1,s1,16
    80003998:	04c92783          	lw	a5,76(s2)
    8000399c:	02f4fe63          	bgeu	s1,a5,800039d8 <dirlookup+0x94>
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    800039a0:	874e                	mv	a4,s3
    800039a2:	86a6                	mv	a3,s1
    800039a4:	8652                	mv	a2,s4
    800039a6:	4581                	li	a1,0
    800039a8:	854a                	mv	a0,s2
    800039aa:	d93ff0ef          	jal	8000373c <readi>
    800039ae:	fd351ee3          	bne	a0,s3,8000398a <dirlookup+0x46>
    if(de.inum == 0)
    800039b2:	fa045783          	lhu	a5,-96(s0)
    800039b6:	d3e5                	beqz	a5,80003996 <dirlookup+0x52>
    if(namecmp(name, de.name) == 0){
    800039b8:	85da                	mv	a1,s6
    800039ba:	8556                	mv	a0,s5
    800039bc:	f73ff0ef          	jal	8000392e <namecmp>
    800039c0:	f979                	bnez	a0,80003996 <dirlookup+0x52>
      if(poff)
    800039c2:	000b8463          	beqz	s7,800039ca <dirlookup+0x86>
        *poff = off;
    800039c6:	009ba023          	sw	s1,0(s7)
      return iget(dp->dev, inum);
    800039ca:	fa045583          	lhu	a1,-96(s0)
    800039ce:	00092503          	lw	a0,0(s2)
    800039d2:	f66ff0ef          	jal	80003138 <iget>
    800039d6:	a011                	j	800039da <dirlookup+0x96>
  return 0;
    800039d8:	4501                	li	a0,0
}
    800039da:	60e6                	ld	ra,88(sp)
    800039dc:	6446                	ld	s0,80(sp)
    800039de:	64a6                	ld	s1,72(sp)
    800039e0:	6906                	ld	s2,64(sp)
    800039e2:	79e2                	ld	s3,56(sp)
    800039e4:	7a42                	ld	s4,48(sp)
    800039e6:	7aa2                	ld	s5,40(sp)
    800039e8:	7b02                	ld	s6,32(sp)
    800039ea:	6be2                	ld	s7,24(sp)
    800039ec:	6125                	addi	sp,sp,96
    800039ee:	8082                	ret

00000000800039f0 <namex>:
// If parent != 0, return the inode for the parent and copy the final
// path element into name, which must have room for DIRSIZ bytes.
// Must be called inside a transaction since it calls iput().
static struct inode*
namex(char *path, int nameiparent, char *name)
{
    800039f0:	711d                	addi	sp,sp,-96
    800039f2:	ec86                	sd	ra,88(sp)
    800039f4:	e8a2                	sd	s0,80(sp)
    800039f6:	e4a6                	sd	s1,72(sp)
    800039f8:	e0ca                	sd	s2,64(sp)
    800039fa:	fc4e                	sd	s3,56(sp)
    800039fc:	f852                	sd	s4,48(sp)
    800039fe:	f456                	sd	s5,40(sp)
    80003a00:	f05a                	sd	s6,32(sp)
    80003a02:	ec5e                	sd	s7,24(sp)
    80003a04:	e862                	sd	s8,16(sp)
    80003a06:	e466                	sd	s9,8(sp)
    80003a08:	e06a                	sd	s10,0(sp)
    80003a0a:	1080                	addi	s0,sp,96
    80003a0c:	84aa                	mv	s1,a0
    80003a0e:	8b2e                	mv	s6,a1
    80003a10:	8ab2                	mv	s5,a2
  struct inode *ip, *next;

  if(*path == '/')
    80003a12:	00054703          	lbu	a4,0(a0)
    80003a16:	02f00793          	li	a5,47
    80003a1a:	00f70f63          	beq	a4,a5,80003a38 <namex+0x48>
    ip = iget(ROOTDEV, ROOTINO);
  else
    ip = idup(myproc()->cwd);
    80003a1e:	828fe0ef          	jal	80001a46 <myproc>
    80003a22:	15053503          	ld	a0,336(a0)
    80003a26:	94fff0ef          	jal	80003374 <idup>
    80003a2a:	8a2a                	mv	s4,a0
  while(*path == '/')
    80003a2c:	02f00993          	li	s3,47
  if(len >= DIRSIZ)
    80003a30:	4c35                	li	s8,13
    memmove(name, s, DIRSIZ);
    80003a32:	4cb9                	li	s9,14

  while((path = skipelem(path, name)) != 0){
    ilock(ip);
    if(ip->type != T_DIR){
    80003a34:	4b85                	li	s7,1
    80003a36:	a879                	j	80003ad4 <namex+0xe4>
    ip = iget(ROOTDEV, ROOTINO);
    80003a38:	4585                	li	a1,1
    80003a3a:	852e                	mv	a0,a1
    80003a3c:	efcff0ef          	jal	80003138 <iget>
    80003a40:	8a2a                	mv	s4,a0
    80003a42:	b7ed                	j	80003a2c <namex+0x3c>
      iunlockput(ip);
    80003a44:	8552                	mv	a0,s4
    80003a46:	b71ff0ef          	jal	800035b6 <iunlockput>
      return 0;
    80003a4a:	4a01                	li	s4,0
  if(nameiparent){
    iput(ip);
    return 0;
  }
  return ip;
}
    80003a4c:	8552                	mv	a0,s4
    80003a4e:	60e6                	ld	ra,88(sp)
    80003a50:	6446                	ld	s0,80(sp)
    80003a52:	64a6                	ld	s1,72(sp)
    80003a54:	6906                	ld	s2,64(sp)
    80003a56:	79e2                	ld	s3,56(sp)
    80003a58:	7a42                	ld	s4,48(sp)
    80003a5a:	7aa2                	ld	s5,40(sp)
    80003a5c:	7b02                	ld	s6,32(sp)
    80003a5e:	6be2                	ld	s7,24(sp)
    80003a60:	6c42                	ld	s8,16(sp)
    80003a62:	6ca2                	ld	s9,8(sp)
    80003a64:	6d02                	ld	s10,0(sp)
    80003a66:	6125                	addi	sp,sp,96
    80003a68:	8082                	ret
      iunlock(ip);
    80003a6a:	8552                	mv	a0,s4
    80003a6c:	9edff0ef          	jal	80003458 <iunlock>
      return ip;
    80003a70:	bff1                	j	80003a4c <namex+0x5c>
      iunlockput(ip);
    80003a72:	8552                	mv	a0,s4
    80003a74:	b43ff0ef          	jal	800035b6 <iunlockput>
      return 0;
    80003a78:	8a4a                	mv	s4,s2
    80003a7a:	bfc9                	j	80003a4c <namex+0x5c>
  len = path - s;
    80003a7c:	40990633          	sub	a2,s2,s1
    80003a80:	00060d1b          	sext.w	s10,a2
  if(len >= DIRSIZ)
    80003a84:	09ac5463          	bge	s8,s10,80003b0c <namex+0x11c>
    memmove(name, s, DIRSIZ);
    80003a88:	8666                	mv	a2,s9
    80003a8a:	85a6                	mv	a1,s1
    80003a8c:	8556                	mv	a0,s5
    80003a8e:	acafd0ef          	jal	80000d58 <memmove>
    80003a92:	84ca                	mv	s1,s2
  while(*path == '/')
    80003a94:	0004c783          	lbu	a5,0(s1)
    80003a98:	01379763          	bne	a5,s3,80003aa6 <namex+0xb6>
    path++;
    80003a9c:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003a9e:	0004c783          	lbu	a5,0(s1)
    80003aa2:	ff378de3          	beq	a5,s3,80003a9c <namex+0xac>
    ilock(ip);
    80003aa6:	8552                	mv	a0,s4
    80003aa8:	903ff0ef          	jal	800033aa <ilock>
    if(ip->type != T_DIR){
    80003aac:	044a1783          	lh	a5,68(s4)
    80003ab0:	f9779ae3          	bne	a5,s7,80003a44 <namex+0x54>
    if(nameiparent && *path == '\0'){
    80003ab4:	000b0563          	beqz	s6,80003abe <namex+0xce>
    80003ab8:	0004c783          	lbu	a5,0(s1)
    80003abc:	d7dd                	beqz	a5,80003a6a <namex+0x7a>
    if((next = dirlookup(ip, name, 0)) == 0){
    80003abe:	4601                	li	a2,0
    80003ac0:	85d6                	mv	a1,s5
    80003ac2:	8552                	mv	a0,s4
    80003ac4:	e81ff0ef          	jal	80003944 <dirlookup>
    80003ac8:	892a                	mv	s2,a0
    80003aca:	d545                	beqz	a0,80003a72 <namex+0x82>
    iunlockput(ip);
    80003acc:	8552                	mv	a0,s4
    80003ace:	ae9ff0ef          	jal	800035b6 <iunlockput>
    ip = next;
    80003ad2:	8a4a                	mv	s4,s2
  while(*path == '/')
    80003ad4:	0004c783          	lbu	a5,0(s1)
    80003ad8:	01379763          	bne	a5,s3,80003ae6 <namex+0xf6>
    path++;
    80003adc:	0485                	addi	s1,s1,1
  while(*path == '/')
    80003ade:	0004c783          	lbu	a5,0(s1)
    80003ae2:	ff378de3          	beq	a5,s3,80003adc <namex+0xec>
  if(*path == 0)
    80003ae6:	cf8d                	beqz	a5,80003b20 <namex+0x130>
  while(*path != '/' && *path != 0)
    80003ae8:	0004c783          	lbu	a5,0(s1)
    80003aec:	fd178713          	addi	a4,a5,-47
    80003af0:	cb19                	beqz	a4,80003b06 <namex+0x116>
    80003af2:	cb91                	beqz	a5,80003b06 <namex+0x116>
    80003af4:	8926                	mv	s2,s1
    path++;
    80003af6:	0905                	addi	s2,s2,1
  while(*path != '/' && *path != 0)
    80003af8:	00094783          	lbu	a5,0(s2)
    80003afc:	fd178713          	addi	a4,a5,-47
    80003b00:	df35                	beqz	a4,80003a7c <namex+0x8c>
    80003b02:	fbf5                	bnez	a5,80003af6 <namex+0x106>
    80003b04:	bfa5                	j	80003a7c <namex+0x8c>
    80003b06:	8926                	mv	s2,s1
  len = path - s;
    80003b08:	4d01                	li	s10,0
    80003b0a:	4601                	li	a2,0
    memmove(name, s, len);
    80003b0c:	2601                	sext.w	a2,a2
    80003b0e:	85a6                	mv	a1,s1
    80003b10:	8556                	mv	a0,s5
    80003b12:	a46fd0ef          	jal	80000d58 <memmove>
    name[len] = 0;
    80003b16:	9d56                	add	s10,s10,s5
    80003b18:	000d0023          	sb	zero,0(s10) # fffffffffffff000 <end+0xffffffff7ffd3eb8>
    80003b1c:	84ca                	mv	s1,s2
    80003b1e:	bf9d                	j	80003a94 <namex+0xa4>
  if(nameiparent){
    80003b20:	f20b06e3          	beqz	s6,80003a4c <namex+0x5c>
    iput(ip);
    80003b24:	8552                	mv	a0,s4
    80003b26:	a07ff0ef          	jal	8000352c <iput>
    return 0;
    80003b2a:	4a01                	li	s4,0
    80003b2c:	b705                	j	80003a4c <namex+0x5c>

0000000080003b2e <dirlink>:
{
    80003b2e:	715d                	addi	sp,sp,-80
    80003b30:	e486                	sd	ra,72(sp)
    80003b32:	e0a2                	sd	s0,64(sp)
    80003b34:	f84a                	sd	s2,48(sp)
    80003b36:	ec56                	sd	s5,24(sp)
    80003b38:	e85a                	sd	s6,16(sp)
    80003b3a:	0880                	addi	s0,sp,80
    80003b3c:	892a                	mv	s2,a0
    80003b3e:	8aae                	mv	s5,a1
    80003b40:	8b32                	mv	s6,a2
  if((ip = dirlookup(dp, name, 0)) != 0){
    80003b42:	4601                	li	a2,0
    80003b44:	e01ff0ef          	jal	80003944 <dirlookup>
    80003b48:	ed1d                	bnez	a0,80003b86 <dirlink+0x58>
    80003b4a:	fc26                	sd	s1,56(sp)
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b4c:	04c92483          	lw	s1,76(s2)
    80003b50:	c4b9                	beqz	s1,80003b9e <dirlink+0x70>
    80003b52:	f44e                	sd	s3,40(sp)
    80003b54:	f052                	sd	s4,32(sp)
    80003b56:	4481                	li	s1,0
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003b58:	fb040a13          	addi	s4,s0,-80
    80003b5c:	49c1                	li	s3,16
    80003b5e:	874e                	mv	a4,s3
    80003b60:	86a6                	mv	a3,s1
    80003b62:	8652                	mv	a2,s4
    80003b64:	4581                	li	a1,0
    80003b66:	854a                	mv	a0,s2
    80003b68:	bd5ff0ef          	jal	8000373c <readi>
    80003b6c:	03351163          	bne	a0,s3,80003b8e <dirlink+0x60>
    if(de.inum == 0)
    80003b70:	fb045783          	lhu	a5,-80(s0)
    80003b74:	c39d                	beqz	a5,80003b9a <dirlink+0x6c>
  for(off = 0; off < dp->size; off += sizeof(de)){
    80003b76:	24c1                	addiw	s1,s1,16
    80003b78:	04c92783          	lw	a5,76(s2)
    80003b7c:	fef4e1e3          	bltu	s1,a5,80003b5e <dirlink+0x30>
    80003b80:	79a2                	ld	s3,40(sp)
    80003b82:	7a02                	ld	s4,32(sp)
    80003b84:	a829                	j	80003b9e <dirlink+0x70>
    iput(ip);
    80003b86:	9a7ff0ef          	jal	8000352c <iput>
    return -1;
    80003b8a:	557d                	li	a0,-1
    80003b8c:	a83d                	j	80003bca <dirlink+0x9c>
      panic("dirlink read");
    80003b8e:	00004517          	auipc	a0,0x4
    80003b92:	93a50513          	addi	a0,a0,-1734 # 800074c8 <etext+0x4c8>
    80003b96:	c8ffc0ef          	jal	80000824 <panic>
    80003b9a:	79a2                	ld	s3,40(sp)
    80003b9c:	7a02                	ld	s4,32(sp)
  strncpy(de.name, name, DIRSIZ);
    80003b9e:	4639                	li	a2,14
    80003ba0:	85d6                	mv	a1,s5
    80003ba2:	fb240513          	addi	a0,s0,-78
    80003ba6:	a60fd0ef          	jal	80000e06 <strncpy>
  de.inum = inum;
    80003baa:	fb641823          	sh	s6,-80(s0)
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80003bae:	4741                	li	a4,16
    80003bb0:	86a6                	mv	a3,s1
    80003bb2:	fb040613          	addi	a2,s0,-80
    80003bb6:	4581                	li	a1,0
    80003bb8:	854a                	mv	a0,s2
    80003bba:	c75ff0ef          	jal	8000382e <writei>
    80003bbe:	1541                	addi	a0,a0,-16
    80003bc0:	00a03533          	snez	a0,a0
    80003bc4:	40a0053b          	negw	a0,a0
    80003bc8:	74e2                	ld	s1,56(sp)
}
    80003bca:	60a6                	ld	ra,72(sp)
    80003bcc:	6406                	ld	s0,64(sp)
    80003bce:	7942                	ld	s2,48(sp)
    80003bd0:	6ae2                	ld	s5,24(sp)
    80003bd2:	6b42                	ld	s6,16(sp)
    80003bd4:	6161                	addi	sp,sp,80
    80003bd6:	8082                	ret

0000000080003bd8 <namei>:

struct inode*
namei(char *path)
{
    80003bd8:	1101                	addi	sp,sp,-32
    80003bda:	ec06                	sd	ra,24(sp)
    80003bdc:	e822                	sd	s0,16(sp)
    80003bde:	1000                	addi	s0,sp,32
  char name[DIRSIZ];
  return namex(path, 0, name);
    80003be0:	fe040613          	addi	a2,s0,-32
    80003be4:	4581                	li	a1,0
    80003be6:	e0bff0ef          	jal	800039f0 <namex>
}
    80003bea:	60e2                	ld	ra,24(sp)
    80003bec:	6442                	ld	s0,16(sp)
    80003bee:	6105                	addi	sp,sp,32
    80003bf0:	8082                	ret

0000000080003bf2 <nameiparent>:

struct inode*
nameiparent(char *path, char *name)
{
    80003bf2:	1141                	addi	sp,sp,-16
    80003bf4:	e406                	sd	ra,8(sp)
    80003bf6:	e022                	sd	s0,0(sp)
    80003bf8:	0800                	addi	s0,sp,16
    80003bfa:	862e                	mv	a2,a1
  return namex(path, 1, name);
    80003bfc:	4585                	li	a1,1
    80003bfe:	df3ff0ef          	jal	800039f0 <namex>
}
    80003c02:	60a2                	ld	ra,8(sp)
    80003c04:	6402                	ld	s0,0(sp)
    80003c06:	0141                	addi	sp,sp,16
    80003c08:	8082                	ret

0000000080003c0a <write_head>:
// Write in-memory log header to disk.
// This is the true point at which the
// current transaction commits.
static void
write_head(void)
{
    80003c0a:	1101                	addi	sp,sp,-32
    80003c0c:	ec06                	sd	ra,24(sp)
    80003c0e:	e822                	sd	s0,16(sp)
    80003c10:	e426                	sd	s1,8(sp)
    80003c12:	e04a                	sd	s2,0(sp)
    80003c14:	1000                	addi	s0,sp,32
  struct buf *buf = bread(log.dev, log.start);
    80003c16:	00026917          	auipc	s2,0x26
    80003c1a:	2f290913          	addi	s2,s2,754 # 80029f08 <log>
    80003c1e:	01892583          	lw	a1,24(s2)
    80003c22:	02492503          	lw	a0,36(s2)
    80003c26:	8ecff0ef          	jal	80002d12 <bread>
    80003c2a:	84aa                	mv	s1,a0
  struct logheader *hb = (struct logheader *) (buf->data);
  int i;
  hb->n = log.lh.n;
    80003c2c:	02892603          	lw	a2,40(s2)
    80003c30:	cd30                	sw	a2,88(a0)
  for (i = 0; i < log.lh.n; i++) {
    80003c32:	00c05f63          	blez	a2,80003c50 <write_head+0x46>
    80003c36:	00026717          	auipc	a4,0x26
    80003c3a:	2fe70713          	addi	a4,a4,766 # 80029f34 <log+0x2c>
    80003c3e:	87aa                	mv	a5,a0
    80003c40:	060a                	slli	a2,a2,0x2
    80003c42:	962a                	add	a2,a2,a0
    hb->block[i] = log.lh.block[i];
    80003c44:	4314                	lw	a3,0(a4)
    80003c46:	cff4                	sw	a3,92(a5)
  for (i = 0; i < log.lh.n; i++) {
    80003c48:	0711                	addi	a4,a4,4
    80003c4a:	0791                	addi	a5,a5,4
    80003c4c:	fec79ce3          	bne	a5,a2,80003c44 <write_head+0x3a>
  }
  bwrite(buf);
    80003c50:	8526                	mv	a0,s1
    80003c52:	996ff0ef          	jal	80002de8 <bwrite>
  brelse(buf);
    80003c56:	8526                	mv	a0,s1
    80003c58:	9c2ff0ef          	jal	80002e1a <brelse>
}
    80003c5c:	60e2                	ld	ra,24(sp)
    80003c5e:	6442                	ld	s0,16(sp)
    80003c60:	64a2                	ld	s1,8(sp)
    80003c62:	6902                	ld	s2,0(sp)
    80003c64:	6105                	addi	sp,sp,32
    80003c66:	8082                	ret

0000000080003c68 <install_trans>:
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c68:	00026797          	auipc	a5,0x26
    80003c6c:	2c87a783          	lw	a5,712(a5) # 80029f30 <log+0x28>
    80003c70:	0cf05163          	blez	a5,80003d32 <install_trans+0xca>
{
    80003c74:	715d                	addi	sp,sp,-80
    80003c76:	e486                	sd	ra,72(sp)
    80003c78:	e0a2                	sd	s0,64(sp)
    80003c7a:	fc26                	sd	s1,56(sp)
    80003c7c:	f84a                	sd	s2,48(sp)
    80003c7e:	f44e                	sd	s3,40(sp)
    80003c80:	f052                	sd	s4,32(sp)
    80003c82:	ec56                	sd	s5,24(sp)
    80003c84:	e85a                	sd	s6,16(sp)
    80003c86:	e45e                	sd	s7,8(sp)
    80003c88:	e062                	sd	s8,0(sp)
    80003c8a:	0880                	addi	s0,sp,80
    80003c8c:	8b2a                	mv	s6,a0
    80003c8e:	00026a97          	auipc	s5,0x26
    80003c92:	2a6a8a93          	addi	s5,s5,678 # 80029f34 <log+0x2c>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003c96:	4981                	li	s3,0
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003c98:	00004c17          	auipc	s8,0x4
    80003c9c:	840c0c13          	addi	s8,s8,-1984 # 800074d8 <etext+0x4d8>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003ca0:	00026a17          	auipc	s4,0x26
    80003ca4:	268a0a13          	addi	s4,s4,616 # 80029f08 <log>
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003ca8:	40000b93          	li	s7,1024
    80003cac:	a025                	j	80003cd4 <install_trans+0x6c>
      printf("recovering tail %d dst %d\n", tail, log.lh.block[tail]);
    80003cae:	000aa603          	lw	a2,0(s5)
    80003cb2:	85ce                	mv	a1,s3
    80003cb4:	8562                	mv	a0,s8
    80003cb6:	845fc0ef          	jal	800004fa <printf>
    80003cba:	a839                	j	80003cd8 <install_trans+0x70>
    brelse(lbuf);
    80003cbc:	854a                	mv	a0,s2
    80003cbe:	95cff0ef          	jal	80002e1a <brelse>
    brelse(dbuf);
    80003cc2:	8526                	mv	a0,s1
    80003cc4:	956ff0ef          	jal	80002e1a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003cc8:	2985                	addiw	s3,s3,1
    80003cca:	0a91                	addi	s5,s5,4
    80003ccc:	028a2783          	lw	a5,40(s4)
    80003cd0:	04f9d563          	bge	s3,a5,80003d1a <install_trans+0xb2>
    if(recovering) {
    80003cd4:	fc0b1de3          	bnez	s6,80003cae <install_trans+0x46>
    struct buf *lbuf = bread(log.dev, log.start+tail+1); // read log block
    80003cd8:	018a2583          	lw	a1,24(s4)
    80003cdc:	013585bb          	addw	a1,a1,s3
    80003ce0:	2585                	addiw	a1,a1,1
    80003ce2:	024a2503          	lw	a0,36(s4)
    80003ce6:	82cff0ef          	jal	80002d12 <bread>
    80003cea:	892a                	mv	s2,a0
    struct buf *dbuf = bread(log.dev, log.lh.block[tail]); // read dst
    80003cec:	000aa583          	lw	a1,0(s5)
    80003cf0:	024a2503          	lw	a0,36(s4)
    80003cf4:	81eff0ef          	jal	80002d12 <bread>
    80003cf8:	84aa                	mv	s1,a0
    memmove(dbuf->data, lbuf->data, BSIZE);  // copy block to dst
    80003cfa:	865e                	mv	a2,s7
    80003cfc:	05890593          	addi	a1,s2,88
    80003d00:	05850513          	addi	a0,a0,88
    80003d04:	854fd0ef          	jal	80000d58 <memmove>
    bwrite(dbuf);  // write dst to disk
    80003d08:	8526                	mv	a0,s1
    80003d0a:	8deff0ef          	jal	80002de8 <bwrite>
    if(recovering == 0)
    80003d0e:	fa0b17e3          	bnez	s6,80003cbc <install_trans+0x54>
      bunpin(dbuf);
    80003d12:	8526                	mv	a0,s1
    80003d14:	9beff0ef          	jal	80002ed2 <bunpin>
    80003d18:	b755                	j	80003cbc <install_trans+0x54>
}
    80003d1a:	60a6                	ld	ra,72(sp)
    80003d1c:	6406                	ld	s0,64(sp)
    80003d1e:	74e2                	ld	s1,56(sp)
    80003d20:	7942                	ld	s2,48(sp)
    80003d22:	79a2                	ld	s3,40(sp)
    80003d24:	7a02                	ld	s4,32(sp)
    80003d26:	6ae2                	ld	s5,24(sp)
    80003d28:	6b42                	ld	s6,16(sp)
    80003d2a:	6ba2                	ld	s7,8(sp)
    80003d2c:	6c02                	ld	s8,0(sp)
    80003d2e:	6161                	addi	sp,sp,80
    80003d30:	8082                	ret
    80003d32:	8082                	ret

0000000080003d34 <initlog>:
{
    80003d34:	7179                	addi	sp,sp,-48
    80003d36:	f406                	sd	ra,40(sp)
    80003d38:	f022                	sd	s0,32(sp)
    80003d3a:	ec26                	sd	s1,24(sp)
    80003d3c:	e84a                	sd	s2,16(sp)
    80003d3e:	e44e                	sd	s3,8(sp)
    80003d40:	1800                	addi	s0,sp,48
    80003d42:	84aa                	mv	s1,a0
    80003d44:	89ae                	mv	s3,a1
  initlock(&log.lock, "log");
    80003d46:	00026917          	auipc	s2,0x26
    80003d4a:	1c290913          	addi	s2,s2,450 # 80029f08 <log>
    80003d4e:	00003597          	auipc	a1,0x3
    80003d52:	7aa58593          	addi	a1,a1,1962 # 800074f8 <etext+0x4f8>
    80003d56:	854a                	mv	a0,s2
    80003d58:	e47fc0ef          	jal	80000b9e <initlock>
  log.start = sb->logstart;
    80003d5c:	0149a583          	lw	a1,20(s3)
    80003d60:	00b92c23          	sw	a1,24(s2)
  log.dev = dev;
    80003d64:	02992223          	sw	s1,36(s2)
  struct buf *buf = bread(log.dev, log.start);
    80003d68:	8526                	mv	a0,s1
    80003d6a:	fa9fe0ef          	jal	80002d12 <bread>
  log.lh.n = lh->n;
    80003d6e:	4d30                	lw	a2,88(a0)
    80003d70:	02c92423          	sw	a2,40(s2)
  for (i = 0; i < log.lh.n; i++) {
    80003d74:	00c05f63          	blez	a2,80003d92 <initlog+0x5e>
    80003d78:	87aa                	mv	a5,a0
    80003d7a:	00026717          	auipc	a4,0x26
    80003d7e:	1ba70713          	addi	a4,a4,442 # 80029f34 <log+0x2c>
    80003d82:	060a                	slli	a2,a2,0x2
    80003d84:	962a                	add	a2,a2,a0
    log.lh.block[i] = lh->block[i];
    80003d86:	4ff4                	lw	a3,92(a5)
    80003d88:	c314                	sw	a3,0(a4)
  for (i = 0; i < log.lh.n; i++) {
    80003d8a:	0791                	addi	a5,a5,4
    80003d8c:	0711                	addi	a4,a4,4
    80003d8e:	fec79ce3          	bne	a5,a2,80003d86 <initlog+0x52>
  brelse(buf);
    80003d92:	888ff0ef          	jal	80002e1a <brelse>

static void
recover_from_log(void)
{
  read_head();
  install_trans(1); // if committed, copy from log to disk
    80003d96:	4505                	li	a0,1
    80003d98:	ed1ff0ef          	jal	80003c68 <install_trans>
  log.lh.n = 0;
    80003d9c:	00026797          	auipc	a5,0x26
    80003da0:	1807aa23          	sw	zero,404(a5) # 80029f30 <log+0x28>
  write_head(); // clear the log
    80003da4:	e67ff0ef          	jal	80003c0a <write_head>
}
    80003da8:	70a2                	ld	ra,40(sp)
    80003daa:	7402                	ld	s0,32(sp)
    80003dac:	64e2                	ld	s1,24(sp)
    80003dae:	6942                	ld	s2,16(sp)
    80003db0:	69a2                	ld	s3,8(sp)
    80003db2:	6145                	addi	sp,sp,48
    80003db4:	8082                	ret

0000000080003db6 <begin_op>:
}

// called at the start of each FS system call.
void
begin_op(void)
{
    80003db6:	1101                	addi	sp,sp,-32
    80003db8:	ec06                	sd	ra,24(sp)
    80003dba:	e822                	sd	s0,16(sp)
    80003dbc:	e426                	sd	s1,8(sp)
    80003dbe:	e04a                	sd	s2,0(sp)
    80003dc0:	1000                	addi	s0,sp,32
  acquire(&log.lock);
    80003dc2:	00026517          	auipc	a0,0x26
    80003dc6:	14650513          	addi	a0,a0,326 # 80029f08 <log>
    80003dca:	e5ffc0ef          	jal	80000c28 <acquire>
  while(1){
    if(log.committing){
    80003dce:	00026497          	auipc	s1,0x26
    80003dd2:	13a48493          	addi	s1,s1,314 # 80029f08 <log>
      sleep(&log, &log.lock);
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003dd6:	4979                	li	s2,30
    80003dd8:	a029                	j	80003de2 <begin_op+0x2c>
      sleep(&log, &log.lock);
    80003dda:	85a6                	mv	a1,s1
    80003ddc:	8526                	mv	a0,s1
    80003dde:	aecfe0ef          	jal	800020ca <sleep>
    if(log.committing){
    80003de2:	509c                	lw	a5,32(s1)
    80003de4:	fbfd                	bnez	a5,80003dda <begin_op+0x24>
    } else if(log.lh.n + (log.outstanding+1)*MAXOPBLOCKS > LOGBLOCKS){
    80003de6:	4cd8                	lw	a4,28(s1)
    80003de8:	2705                	addiw	a4,a4,1
    80003dea:	0027179b          	slliw	a5,a4,0x2
    80003dee:	9fb9                	addw	a5,a5,a4
    80003df0:	0017979b          	slliw	a5,a5,0x1
    80003df4:	5494                	lw	a3,40(s1)
    80003df6:	9fb5                	addw	a5,a5,a3
    80003df8:	00f95763          	bge	s2,a5,80003e06 <begin_op+0x50>
      // this op might exhaust log space; wait for commit.
      sleep(&log, &log.lock);
    80003dfc:	85a6                	mv	a1,s1
    80003dfe:	8526                	mv	a0,s1
    80003e00:	acafe0ef          	jal	800020ca <sleep>
    80003e04:	bff9                	j	80003de2 <begin_op+0x2c>
    } else {
      log.outstanding += 1;
    80003e06:	00026797          	auipc	a5,0x26
    80003e0a:	10e7af23          	sw	a4,286(a5) # 80029f24 <log+0x1c>
      release(&log.lock);
    80003e0e:	00026517          	auipc	a0,0x26
    80003e12:	0fa50513          	addi	a0,a0,250 # 80029f08 <log>
    80003e16:	ea7fc0ef          	jal	80000cbc <release>
      break;
    }
  }
}
    80003e1a:	60e2                	ld	ra,24(sp)
    80003e1c:	6442                	ld	s0,16(sp)
    80003e1e:	64a2                	ld	s1,8(sp)
    80003e20:	6902                	ld	s2,0(sp)
    80003e22:	6105                	addi	sp,sp,32
    80003e24:	8082                	ret

0000000080003e26 <end_op>:

// called at the end of each FS system call.
// commits if this was the last outstanding operation.
void
end_op(void)
{
    80003e26:	7139                	addi	sp,sp,-64
    80003e28:	fc06                	sd	ra,56(sp)
    80003e2a:	f822                	sd	s0,48(sp)
    80003e2c:	f426                	sd	s1,40(sp)
    80003e2e:	f04a                	sd	s2,32(sp)
    80003e30:	0080                	addi	s0,sp,64
  int do_commit = 0;

  acquire(&log.lock);
    80003e32:	00026497          	auipc	s1,0x26
    80003e36:	0d648493          	addi	s1,s1,214 # 80029f08 <log>
    80003e3a:	8526                	mv	a0,s1
    80003e3c:	dedfc0ef          	jal	80000c28 <acquire>
  log.outstanding -= 1;
    80003e40:	4cdc                	lw	a5,28(s1)
    80003e42:	37fd                	addiw	a5,a5,-1
    80003e44:	893e                	mv	s2,a5
    80003e46:	ccdc                	sw	a5,28(s1)
  if(log.committing)
    80003e48:	509c                	lw	a5,32(s1)
    80003e4a:	e7b1                	bnez	a5,80003e96 <end_op+0x70>
    panic("log.committing");
  if(log.outstanding == 0){
    80003e4c:	04091e63          	bnez	s2,80003ea8 <end_op+0x82>
    do_commit = 1;
    log.committing = 1;
    80003e50:	00026497          	auipc	s1,0x26
    80003e54:	0b848493          	addi	s1,s1,184 # 80029f08 <log>
    80003e58:	4785                	li	a5,1
    80003e5a:	d09c                	sw	a5,32(s1)
    // begin_op() may be waiting for log space,
    // and decrementing log.outstanding has decreased
    // the amount of reserved space.
    wakeup(&log);
  }
  release(&log.lock);
    80003e5c:	8526                	mv	a0,s1
    80003e5e:	e5ffc0ef          	jal	80000cbc <release>
}

static void
commit()
{
  if (log.lh.n > 0) {
    80003e62:	549c                	lw	a5,40(s1)
    80003e64:	06f04463          	bgtz	a5,80003ecc <end_op+0xa6>
    acquire(&log.lock);
    80003e68:	00026517          	auipc	a0,0x26
    80003e6c:	0a050513          	addi	a0,a0,160 # 80029f08 <log>
    80003e70:	db9fc0ef          	jal	80000c28 <acquire>
    log.committing = 0;
    80003e74:	00026797          	auipc	a5,0x26
    80003e78:	0a07aa23          	sw	zero,180(a5) # 80029f28 <log+0x20>
    wakeup(&log);
    80003e7c:	00026517          	auipc	a0,0x26
    80003e80:	08c50513          	addi	a0,a0,140 # 80029f08 <log>
    80003e84:	a92fe0ef          	jal	80002116 <wakeup>
    release(&log.lock);
    80003e88:	00026517          	auipc	a0,0x26
    80003e8c:	08050513          	addi	a0,a0,128 # 80029f08 <log>
    80003e90:	e2dfc0ef          	jal	80000cbc <release>
}
    80003e94:	a035                	j	80003ec0 <end_op+0x9a>
    80003e96:	ec4e                	sd	s3,24(sp)
    80003e98:	e852                	sd	s4,16(sp)
    80003e9a:	e456                	sd	s5,8(sp)
    panic("log.committing");
    80003e9c:	00003517          	auipc	a0,0x3
    80003ea0:	66450513          	addi	a0,a0,1636 # 80007500 <etext+0x500>
    80003ea4:	981fc0ef          	jal	80000824 <panic>
    wakeup(&log);
    80003ea8:	00026517          	auipc	a0,0x26
    80003eac:	06050513          	addi	a0,a0,96 # 80029f08 <log>
    80003eb0:	a66fe0ef          	jal	80002116 <wakeup>
  release(&log.lock);
    80003eb4:	00026517          	auipc	a0,0x26
    80003eb8:	05450513          	addi	a0,a0,84 # 80029f08 <log>
    80003ebc:	e01fc0ef          	jal	80000cbc <release>
}
    80003ec0:	70e2                	ld	ra,56(sp)
    80003ec2:	7442                	ld	s0,48(sp)
    80003ec4:	74a2                	ld	s1,40(sp)
    80003ec6:	7902                	ld	s2,32(sp)
    80003ec8:	6121                	addi	sp,sp,64
    80003eca:	8082                	ret
    80003ecc:	ec4e                	sd	s3,24(sp)
    80003ece:	e852                	sd	s4,16(sp)
    80003ed0:	e456                	sd	s5,8(sp)
  for (tail = 0; tail < log.lh.n; tail++) {
    80003ed2:	00026a97          	auipc	s5,0x26
    80003ed6:	062a8a93          	addi	s5,s5,98 # 80029f34 <log+0x2c>
    struct buf *to = bread(log.dev, log.start+tail+1); // log block
    80003eda:	00026a17          	auipc	s4,0x26
    80003ede:	02ea0a13          	addi	s4,s4,46 # 80029f08 <log>
    80003ee2:	018a2583          	lw	a1,24(s4)
    80003ee6:	012585bb          	addw	a1,a1,s2
    80003eea:	2585                	addiw	a1,a1,1
    80003eec:	024a2503          	lw	a0,36(s4)
    80003ef0:	e23fe0ef          	jal	80002d12 <bread>
    80003ef4:	84aa                	mv	s1,a0
    struct buf *from = bread(log.dev, log.lh.block[tail]); // cache block
    80003ef6:	000aa583          	lw	a1,0(s5)
    80003efa:	024a2503          	lw	a0,36(s4)
    80003efe:	e15fe0ef          	jal	80002d12 <bread>
    80003f02:	89aa                	mv	s3,a0
    memmove(to->data, from->data, BSIZE);
    80003f04:	40000613          	li	a2,1024
    80003f08:	05850593          	addi	a1,a0,88
    80003f0c:	05848513          	addi	a0,s1,88
    80003f10:	e49fc0ef          	jal	80000d58 <memmove>
    bwrite(to);  // write the log
    80003f14:	8526                	mv	a0,s1
    80003f16:	ed3fe0ef          	jal	80002de8 <bwrite>
    brelse(from);
    80003f1a:	854e                	mv	a0,s3
    80003f1c:	efffe0ef          	jal	80002e1a <brelse>
    brelse(to);
    80003f20:	8526                	mv	a0,s1
    80003f22:	ef9fe0ef          	jal	80002e1a <brelse>
  for (tail = 0; tail < log.lh.n; tail++) {
    80003f26:	2905                	addiw	s2,s2,1
    80003f28:	0a91                	addi	s5,s5,4
    80003f2a:	028a2783          	lw	a5,40(s4)
    80003f2e:	faf94ae3          	blt	s2,a5,80003ee2 <end_op+0xbc>
    write_log();     // Write modified blocks from cache to log
    write_head();    // Write header to disk -- the real commit
    80003f32:	cd9ff0ef          	jal	80003c0a <write_head>
    install_trans(0); // Now install writes to home locations
    80003f36:	4501                	li	a0,0
    80003f38:	d31ff0ef          	jal	80003c68 <install_trans>
    log.lh.n = 0;
    80003f3c:	00026797          	auipc	a5,0x26
    80003f40:	fe07aa23          	sw	zero,-12(a5) # 80029f30 <log+0x28>
    write_head();    // Erase the transaction from the log
    80003f44:	cc7ff0ef          	jal	80003c0a <write_head>
    80003f48:	69e2                	ld	s3,24(sp)
    80003f4a:	6a42                	ld	s4,16(sp)
    80003f4c:	6aa2                	ld	s5,8(sp)
    80003f4e:	bf29                	j	80003e68 <end_op+0x42>

0000000080003f50 <log_write>:
//   modify bp->data[]
//   log_write(bp)
//   brelse(bp)
void
log_write(struct buf *b)
{
    80003f50:	1101                	addi	sp,sp,-32
    80003f52:	ec06                	sd	ra,24(sp)
    80003f54:	e822                	sd	s0,16(sp)
    80003f56:	e426                	sd	s1,8(sp)
    80003f58:	1000                	addi	s0,sp,32
    80003f5a:	84aa                	mv	s1,a0
  int i;

  acquire(&log.lock);
    80003f5c:	00026517          	auipc	a0,0x26
    80003f60:	fac50513          	addi	a0,a0,-84 # 80029f08 <log>
    80003f64:	cc5fc0ef          	jal	80000c28 <acquire>
  if (log.lh.n >= LOGBLOCKS)
    80003f68:	00026617          	auipc	a2,0x26
    80003f6c:	fc862603          	lw	a2,-56(a2) # 80029f30 <log+0x28>
    80003f70:	47f5                	li	a5,29
    80003f72:	04c7cd63          	blt	a5,a2,80003fcc <log_write+0x7c>
    panic("too big a transaction");
  if (log.outstanding < 1)
    80003f76:	00026797          	auipc	a5,0x26
    80003f7a:	fae7a783          	lw	a5,-82(a5) # 80029f24 <log+0x1c>
    80003f7e:	04f05d63          	blez	a5,80003fd8 <log_write+0x88>
    panic("log_write outside of trans");

  for (i = 0; i < log.lh.n; i++) {
    80003f82:	4781                	li	a5,0
    80003f84:	06c05063          	blez	a2,80003fe4 <log_write+0x94>
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003f88:	44cc                	lw	a1,12(s1)
    80003f8a:	00026717          	auipc	a4,0x26
    80003f8e:	faa70713          	addi	a4,a4,-86 # 80029f34 <log+0x2c>
  for (i = 0; i < log.lh.n; i++) {
    80003f92:	4781                	li	a5,0
    if (log.lh.block[i] == b->blockno)   // log absorption
    80003f94:	4314                	lw	a3,0(a4)
    80003f96:	04b68763          	beq	a3,a1,80003fe4 <log_write+0x94>
  for (i = 0; i < log.lh.n; i++) {
    80003f9a:	2785                	addiw	a5,a5,1
    80003f9c:	0711                	addi	a4,a4,4
    80003f9e:	fef61be3          	bne	a2,a5,80003f94 <log_write+0x44>
      break;
  }
  log.lh.block[i] = b->blockno;
    80003fa2:	060a                	slli	a2,a2,0x2
    80003fa4:	02060613          	addi	a2,a2,32
    80003fa8:	00026797          	auipc	a5,0x26
    80003fac:	f6078793          	addi	a5,a5,-160 # 80029f08 <log>
    80003fb0:	97b2                	add	a5,a5,a2
    80003fb2:	44d8                	lw	a4,12(s1)
    80003fb4:	c7d8                	sw	a4,12(a5)
  if (i == log.lh.n) {  // Add new block to log?
    bpin(b);
    80003fb6:	8526                	mv	a0,s1
    80003fb8:	ee7fe0ef          	jal	80002e9e <bpin>
    log.lh.n++;
    80003fbc:	00026717          	auipc	a4,0x26
    80003fc0:	f4c70713          	addi	a4,a4,-180 # 80029f08 <log>
    80003fc4:	571c                	lw	a5,40(a4)
    80003fc6:	2785                	addiw	a5,a5,1
    80003fc8:	d71c                	sw	a5,40(a4)
    80003fca:	a815                	j	80003ffe <log_write+0xae>
    panic("too big a transaction");
    80003fcc:	00003517          	auipc	a0,0x3
    80003fd0:	54450513          	addi	a0,a0,1348 # 80007510 <etext+0x510>
    80003fd4:	851fc0ef          	jal	80000824 <panic>
    panic("log_write outside of trans");
    80003fd8:	00003517          	auipc	a0,0x3
    80003fdc:	55050513          	addi	a0,a0,1360 # 80007528 <etext+0x528>
    80003fe0:	845fc0ef          	jal	80000824 <panic>
  log.lh.block[i] = b->blockno;
    80003fe4:	00279693          	slli	a3,a5,0x2
    80003fe8:	02068693          	addi	a3,a3,32
    80003fec:	00026717          	auipc	a4,0x26
    80003ff0:	f1c70713          	addi	a4,a4,-228 # 80029f08 <log>
    80003ff4:	9736                	add	a4,a4,a3
    80003ff6:	44d4                	lw	a3,12(s1)
    80003ff8:	c754                	sw	a3,12(a4)
  if (i == log.lh.n) {  // Add new block to log?
    80003ffa:	faf60ee3          	beq	a2,a5,80003fb6 <log_write+0x66>
  }
  release(&log.lock);
    80003ffe:	00026517          	auipc	a0,0x26
    80004002:	f0a50513          	addi	a0,a0,-246 # 80029f08 <log>
    80004006:	cb7fc0ef          	jal	80000cbc <release>
}
    8000400a:	60e2                	ld	ra,24(sp)
    8000400c:	6442                	ld	s0,16(sp)
    8000400e:	64a2                	ld	s1,8(sp)
    80004010:	6105                	addi	sp,sp,32
    80004012:	8082                	ret

0000000080004014 <initsleeplock>:
#include "proc.h"
#include "sleeplock.h"

void
initsleeplock(struct sleeplock *lk, char *name)
{
    80004014:	1101                	addi	sp,sp,-32
    80004016:	ec06                	sd	ra,24(sp)
    80004018:	e822                	sd	s0,16(sp)
    8000401a:	e426                	sd	s1,8(sp)
    8000401c:	e04a                	sd	s2,0(sp)
    8000401e:	1000                	addi	s0,sp,32
    80004020:	84aa                	mv	s1,a0
    80004022:	892e                	mv	s2,a1
  initlock(&lk->lk, "sleep lock");
    80004024:	00003597          	auipc	a1,0x3
    80004028:	52458593          	addi	a1,a1,1316 # 80007548 <etext+0x548>
    8000402c:	0521                	addi	a0,a0,8
    8000402e:	b71fc0ef          	jal	80000b9e <initlock>
  lk->name = name;
    80004032:	0324b023          	sd	s2,32(s1)
  lk->locked = 0;
    80004036:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    8000403a:	0204a423          	sw	zero,40(s1)
}
    8000403e:	60e2                	ld	ra,24(sp)
    80004040:	6442                	ld	s0,16(sp)
    80004042:	64a2                	ld	s1,8(sp)
    80004044:	6902                	ld	s2,0(sp)
    80004046:	6105                	addi	sp,sp,32
    80004048:	8082                	ret

000000008000404a <acquiresleep>:

void
acquiresleep(struct sleeplock *lk)
{
    8000404a:	1101                	addi	sp,sp,-32
    8000404c:	ec06                	sd	ra,24(sp)
    8000404e:	e822                	sd	s0,16(sp)
    80004050:	e426                	sd	s1,8(sp)
    80004052:	e04a                	sd	s2,0(sp)
    80004054:	1000                	addi	s0,sp,32
    80004056:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    80004058:	00850913          	addi	s2,a0,8
    8000405c:	854a                	mv	a0,s2
    8000405e:	bcbfc0ef          	jal	80000c28 <acquire>
  while (lk->locked) {
    80004062:	409c                	lw	a5,0(s1)
    80004064:	c799                	beqz	a5,80004072 <acquiresleep+0x28>
    sleep(lk, &lk->lk);
    80004066:	85ca                	mv	a1,s2
    80004068:	8526                	mv	a0,s1
    8000406a:	860fe0ef          	jal	800020ca <sleep>
  while (lk->locked) {
    8000406e:	409c                	lw	a5,0(s1)
    80004070:	fbfd                	bnez	a5,80004066 <acquiresleep+0x1c>
  }
  lk->locked = 1;
    80004072:	4785                	li	a5,1
    80004074:	c09c                	sw	a5,0(s1)
  lk->pid = myproc()->pid;
    80004076:	9d1fd0ef          	jal	80001a46 <myproc>
    8000407a:	591c                	lw	a5,48(a0)
    8000407c:	d49c                	sw	a5,40(s1)
  release(&lk->lk);
    8000407e:	854a                	mv	a0,s2
    80004080:	c3dfc0ef          	jal	80000cbc <release>
}
    80004084:	60e2                	ld	ra,24(sp)
    80004086:	6442                	ld	s0,16(sp)
    80004088:	64a2                	ld	s1,8(sp)
    8000408a:	6902                	ld	s2,0(sp)
    8000408c:	6105                	addi	sp,sp,32
    8000408e:	8082                	ret

0000000080004090 <releasesleep>:

void
releasesleep(struct sleeplock *lk)
{
    80004090:	1101                	addi	sp,sp,-32
    80004092:	ec06                	sd	ra,24(sp)
    80004094:	e822                	sd	s0,16(sp)
    80004096:	e426                	sd	s1,8(sp)
    80004098:	e04a                	sd	s2,0(sp)
    8000409a:	1000                	addi	s0,sp,32
    8000409c:	84aa                	mv	s1,a0
  acquire(&lk->lk);
    8000409e:	00850913          	addi	s2,a0,8
    800040a2:	854a                	mv	a0,s2
    800040a4:	b85fc0ef          	jal	80000c28 <acquire>
  lk->locked = 0;
    800040a8:	0004a023          	sw	zero,0(s1)
  lk->pid = 0;
    800040ac:	0204a423          	sw	zero,40(s1)
  wakeup(lk);
    800040b0:	8526                	mv	a0,s1
    800040b2:	864fe0ef          	jal	80002116 <wakeup>
  release(&lk->lk);
    800040b6:	854a                	mv	a0,s2
    800040b8:	c05fc0ef          	jal	80000cbc <release>
}
    800040bc:	60e2                	ld	ra,24(sp)
    800040be:	6442                	ld	s0,16(sp)
    800040c0:	64a2                	ld	s1,8(sp)
    800040c2:	6902                	ld	s2,0(sp)
    800040c4:	6105                	addi	sp,sp,32
    800040c6:	8082                	ret

00000000800040c8 <holdingsleep>:

int
holdingsleep(struct sleeplock *lk)
{
    800040c8:	7179                	addi	sp,sp,-48
    800040ca:	f406                	sd	ra,40(sp)
    800040cc:	f022                	sd	s0,32(sp)
    800040ce:	ec26                	sd	s1,24(sp)
    800040d0:	e84a                	sd	s2,16(sp)
    800040d2:	1800                	addi	s0,sp,48
    800040d4:	84aa                	mv	s1,a0
  int r;
  
  acquire(&lk->lk);
    800040d6:	00850913          	addi	s2,a0,8
    800040da:	854a                	mv	a0,s2
    800040dc:	b4dfc0ef          	jal	80000c28 <acquire>
  r = lk->locked && (lk->pid == myproc()->pid);
    800040e0:	409c                	lw	a5,0(s1)
    800040e2:	ef81                	bnez	a5,800040fa <holdingsleep+0x32>
    800040e4:	4481                	li	s1,0
  release(&lk->lk);
    800040e6:	854a                	mv	a0,s2
    800040e8:	bd5fc0ef          	jal	80000cbc <release>
  return r;
}
    800040ec:	8526                	mv	a0,s1
    800040ee:	70a2                	ld	ra,40(sp)
    800040f0:	7402                	ld	s0,32(sp)
    800040f2:	64e2                	ld	s1,24(sp)
    800040f4:	6942                	ld	s2,16(sp)
    800040f6:	6145                	addi	sp,sp,48
    800040f8:	8082                	ret
    800040fa:	e44e                	sd	s3,8(sp)
  r = lk->locked && (lk->pid == myproc()->pid);
    800040fc:	0284a983          	lw	s3,40(s1)
    80004100:	947fd0ef          	jal	80001a46 <myproc>
    80004104:	5904                	lw	s1,48(a0)
    80004106:	413484b3          	sub	s1,s1,s3
    8000410a:	0014b493          	seqz	s1,s1
    8000410e:	69a2                	ld	s3,8(sp)
    80004110:	bfd9                	j	800040e6 <holdingsleep+0x1e>

0000000080004112 <fileinit>:
  struct file file[NFILE];
} ftable;

void
fileinit(void)
{
    80004112:	1141                	addi	sp,sp,-16
    80004114:	e406                	sd	ra,8(sp)
    80004116:	e022                	sd	s0,0(sp)
    80004118:	0800                	addi	s0,sp,16
  initlock(&ftable.lock, "ftable");
    8000411a:	00003597          	auipc	a1,0x3
    8000411e:	43e58593          	addi	a1,a1,1086 # 80007558 <etext+0x558>
    80004122:	00026517          	auipc	a0,0x26
    80004126:	f2e50513          	addi	a0,a0,-210 # 8002a050 <ftable>
    8000412a:	a75fc0ef          	jal	80000b9e <initlock>
}
    8000412e:	60a2                	ld	ra,8(sp)
    80004130:	6402                	ld	s0,0(sp)
    80004132:	0141                	addi	sp,sp,16
    80004134:	8082                	ret

0000000080004136 <filealloc>:

// Allocate a file structure.
struct file*
filealloc(void)
{
    80004136:	1101                	addi	sp,sp,-32
    80004138:	ec06                	sd	ra,24(sp)
    8000413a:	e822                	sd	s0,16(sp)
    8000413c:	e426                	sd	s1,8(sp)
    8000413e:	1000                	addi	s0,sp,32
  struct file *f;

  acquire(&ftable.lock);
    80004140:	00026517          	auipc	a0,0x26
    80004144:	f1050513          	addi	a0,a0,-240 # 8002a050 <ftable>
    80004148:	ae1fc0ef          	jal	80000c28 <acquire>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    8000414c:	00026497          	auipc	s1,0x26
    80004150:	f1c48493          	addi	s1,s1,-228 # 8002a068 <ftable+0x18>
    80004154:	00027717          	auipc	a4,0x27
    80004158:	eb470713          	addi	a4,a4,-332 # 8002b008 <disk>
    if(f->ref == 0){
    8000415c:	40dc                	lw	a5,4(s1)
    8000415e:	cf89                	beqz	a5,80004178 <filealloc+0x42>
  for(f = ftable.file; f < ftable.file + NFILE; f++){
    80004160:	02848493          	addi	s1,s1,40
    80004164:	fee49ce3          	bne	s1,a4,8000415c <filealloc+0x26>
      f->ref = 1;
      release(&ftable.lock);
      return f;
    }
  }
  release(&ftable.lock);
    80004168:	00026517          	auipc	a0,0x26
    8000416c:	ee850513          	addi	a0,a0,-280 # 8002a050 <ftable>
    80004170:	b4dfc0ef          	jal	80000cbc <release>
  return 0;
    80004174:	4481                	li	s1,0
    80004176:	a809                	j	80004188 <filealloc+0x52>
      f->ref = 1;
    80004178:	4785                	li	a5,1
    8000417a:	c0dc                	sw	a5,4(s1)
      release(&ftable.lock);
    8000417c:	00026517          	auipc	a0,0x26
    80004180:	ed450513          	addi	a0,a0,-300 # 8002a050 <ftable>
    80004184:	b39fc0ef          	jal	80000cbc <release>
}
    80004188:	8526                	mv	a0,s1
    8000418a:	60e2                	ld	ra,24(sp)
    8000418c:	6442                	ld	s0,16(sp)
    8000418e:	64a2                	ld	s1,8(sp)
    80004190:	6105                	addi	sp,sp,32
    80004192:	8082                	ret

0000000080004194 <filedup>:

// Increment ref count for file f.
struct file*
filedup(struct file *f)
{
    80004194:	1101                	addi	sp,sp,-32
    80004196:	ec06                	sd	ra,24(sp)
    80004198:	e822                	sd	s0,16(sp)
    8000419a:	e426                	sd	s1,8(sp)
    8000419c:	1000                	addi	s0,sp,32
    8000419e:	84aa                	mv	s1,a0
  acquire(&ftable.lock);
    800041a0:	00026517          	auipc	a0,0x26
    800041a4:	eb050513          	addi	a0,a0,-336 # 8002a050 <ftable>
    800041a8:	a81fc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    800041ac:	40dc                	lw	a5,4(s1)
    800041ae:	02f05063          	blez	a5,800041ce <filedup+0x3a>
    panic("filedup");
  f->ref++;
    800041b2:	2785                	addiw	a5,a5,1
    800041b4:	c0dc                	sw	a5,4(s1)
  release(&ftable.lock);
    800041b6:	00026517          	auipc	a0,0x26
    800041ba:	e9a50513          	addi	a0,a0,-358 # 8002a050 <ftable>
    800041be:	afffc0ef          	jal	80000cbc <release>
  return f;
}
    800041c2:	8526                	mv	a0,s1
    800041c4:	60e2                	ld	ra,24(sp)
    800041c6:	6442                	ld	s0,16(sp)
    800041c8:	64a2                	ld	s1,8(sp)
    800041ca:	6105                	addi	sp,sp,32
    800041cc:	8082                	ret
    panic("filedup");
    800041ce:	00003517          	auipc	a0,0x3
    800041d2:	39250513          	addi	a0,a0,914 # 80007560 <etext+0x560>
    800041d6:	e4efc0ef          	jal	80000824 <panic>

00000000800041da <fileclose>:

// Close file f.  (Decrement ref count, close when reaches 0.)
void
fileclose(struct file *f)
{
    800041da:	7139                	addi	sp,sp,-64
    800041dc:	fc06                	sd	ra,56(sp)
    800041de:	f822                	sd	s0,48(sp)
    800041e0:	f426                	sd	s1,40(sp)
    800041e2:	0080                	addi	s0,sp,64
    800041e4:	84aa                	mv	s1,a0
  struct file ff;

  acquire(&ftable.lock);
    800041e6:	00026517          	auipc	a0,0x26
    800041ea:	e6a50513          	addi	a0,a0,-406 # 8002a050 <ftable>
    800041ee:	a3bfc0ef          	jal	80000c28 <acquire>
  if(f->ref < 1)
    800041f2:	40dc                	lw	a5,4(s1)
    800041f4:	04f05a63          	blez	a5,80004248 <fileclose+0x6e>
    panic("fileclose");
  if(--f->ref > 0){
    800041f8:	37fd                	addiw	a5,a5,-1
    800041fa:	c0dc                	sw	a5,4(s1)
    800041fc:	06f04063          	bgtz	a5,8000425c <fileclose+0x82>
    80004200:	f04a                	sd	s2,32(sp)
    80004202:	ec4e                	sd	s3,24(sp)
    80004204:	e852                	sd	s4,16(sp)
    80004206:	e456                	sd	s5,8(sp)
    release(&ftable.lock);
    return;
  }
  ff = *f;
    80004208:	0004a903          	lw	s2,0(s1)
    8000420c:	0094c783          	lbu	a5,9(s1)
    80004210:	89be                	mv	s3,a5
    80004212:	689c                	ld	a5,16(s1)
    80004214:	8a3e                	mv	s4,a5
    80004216:	6c9c                	ld	a5,24(s1)
    80004218:	8abe                	mv	s5,a5
  f->ref = 0;
    8000421a:	0004a223          	sw	zero,4(s1)
  f->type = FD_NONE;
    8000421e:	0004a023          	sw	zero,0(s1)
  release(&ftable.lock);
    80004222:	00026517          	auipc	a0,0x26
    80004226:	e2e50513          	addi	a0,a0,-466 # 8002a050 <ftable>
    8000422a:	a93fc0ef          	jal	80000cbc <release>

  if(ff.type == FD_PIPE){
    8000422e:	4785                	li	a5,1
    80004230:	04f90163          	beq	s2,a5,80004272 <fileclose+0x98>
    pipeclose(ff.pipe, ff.writable);
  } else if(ff.type == FD_INODE || ff.type == FD_DEVICE){
    80004234:	ffe9079b          	addiw	a5,s2,-2
    80004238:	4705                	li	a4,1
    8000423a:	04f77563          	bgeu	a4,a5,80004284 <fileclose+0xaa>
    8000423e:	7902                	ld	s2,32(sp)
    80004240:	69e2                	ld	s3,24(sp)
    80004242:	6a42                	ld	s4,16(sp)
    80004244:	6aa2                	ld	s5,8(sp)
    80004246:	a00d                	j	80004268 <fileclose+0x8e>
    80004248:	f04a                	sd	s2,32(sp)
    8000424a:	ec4e                	sd	s3,24(sp)
    8000424c:	e852                	sd	s4,16(sp)
    8000424e:	e456                	sd	s5,8(sp)
    panic("fileclose");
    80004250:	00003517          	auipc	a0,0x3
    80004254:	31850513          	addi	a0,a0,792 # 80007568 <etext+0x568>
    80004258:	dccfc0ef          	jal	80000824 <panic>
    release(&ftable.lock);
    8000425c:	00026517          	auipc	a0,0x26
    80004260:	df450513          	addi	a0,a0,-524 # 8002a050 <ftable>
    80004264:	a59fc0ef          	jal	80000cbc <release>
    begin_op();
    iput(ff.ip);
    end_op();
  }
}
    80004268:	70e2                	ld	ra,56(sp)
    8000426a:	7442                	ld	s0,48(sp)
    8000426c:	74a2                	ld	s1,40(sp)
    8000426e:	6121                	addi	sp,sp,64
    80004270:	8082                	ret
    pipeclose(ff.pipe, ff.writable);
    80004272:	85ce                	mv	a1,s3
    80004274:	8552                	mv	a0,s4
    80004276:	348000ef          	jal	800045be <pipeclose>
    8000427a:	7902                	ld	s2,32(sp)
    8000427c:	69e2                	ld	s3,24(sp)
    8000427e:	6a42                	ld	s4,16(sp)
    80004280:	6aa2                	ld	s5,8(sp)
    80004282:	b7dd                	j	80004268 <fileclose+0x8e>
    begin_op();
    80004284:	b33ff0ef          	jal	80003db6 <begin_op>
    iput(ff.ip);
    80004288:	8556                	mv	a0,s5
    8000428a:	aa2ff0ef          	jal	8000352c <iput>
    end_op();
    8000428e:	b99ff0ef          	jal	80003e26 <end_op>
    80004292:	7902                	ld	s2,32(sp)
    80004294:	69e2                	ld	s3,24(sp)
    80004296:	6a42                	ld	s4,16(sp)
    80004298:	6aa2                	ld	s5,8(sp)
    8000429a:	b7f9                	j	80004268 <fileclose+0x8e>

000000008000429c <filestat>:

// Get metadata about file f.
// addr is a user virtual address, pointing to a struct stat.
int
filestat(struct file *f, uint64 addr)
{
    8000429c:	715d                	addi	sp,sp,-80
    8000429e:	e486                	sd	ra,72(sp)
    800042a0:	e0a2                	sd	s0,64(sp)
    800042a2:	fc26                	sd	s1,56(sp)
    800042a4:	f052                	sd	s4,32(sp)
    800042a6:	0880                	addi	s0,sp,80
    800042a8:	84aa                	mv	s1,a0
    800042aa:	8a2e                	mv	s4,a1
  struct proc *p = myproc();
    800042ac:	f9afd0ef          	jal	80001a46 <myproc>
  struct stat st;
  
  if(f->type == FD_INODE || f->type == FD_DEVICE){
    800042b0:	409c                	lw	a5,0(s1)
    800042b2:	37f9                	addiw	a5,a5,-2
    800042b4:	4705                	li	a4,1
    800042b6:	04f76263          	bltu	a4,a5,800042fa <filestat+0x5e>
    800042ba:	f84a                	sd	s2,48(sp)
    800042bc:	f44e                	sd	s3,40(sp)
    800042be:	89aa                	mv	s3,a0
    ilock(f->ip);
    800042c0:	6c88                	ld	a0,24(s1)
    800042c2:	8e8ff0ef          	jal	800033aa <ilock>
    stati(f->ip, &st);
    800042c6:	fb840913          	addi	s2,s0,-72
    800042ca:	85ca                	mv	a1,s2
    800042cc:	6c88                	ld	a0,24(s1)
    800042ce:	c40ff0ef          	jal	8000370e <stati>
    iunlock(f->ip);
    800042d2:	6c88                	ld	a0,24(s1)
    800042d4:	984ff0ef          	jal	80003458 <iunlock>
    if(copyout(p->pagetable, addr, (char *)&st, sizeof(st)) < 0)
    800042d8:	46e1                	li	a3,24
    800042da:	864a                	mv	a2,s2
    800042dc:	85d2                	mv	a1,s4
    800042de:	0509b503          	ld	a0,80(s3)
    800042e2:	ccefd0ef          	jal	800017b0 <copyout>
    800042e6:	41f5551b          	sraiw	a0,a0,0x1f
    800042ea:	7942                	ld	s2,48(sp)
    800042ec:	79a2                	ld	s3,40(sp)
      return -1;
    return 0;
  }
  return -1;
}
    800042ee:	60a6                	ld	ra,72(sp)
    800042f0:	6406                	ld	s0,64(sp)
    800042f2:	74e2                	ld	s1,56(sp)
    800042f4:	7a02                	ld	s4,32(sp)
    800042f6:	6161                	addi	sp,sp,80
    800042f8:	8082                	ret
  return -1;
    800042fa:	557d                	li	a0,-1
    800042fc:	bfcd                	j	800042ee <filestat+0x52>

00000000800042fe <fileread>:

// Read from file f.
// addr is a user virtual address.
int
fileread(struct file *f, uint64 addr, int n)
{
    800042fe:	7179                	addi	sp,sp,-48
    80004300:	f406                	sd	ra,40(sp)
    80004302:	f022                	sd	s0,32(sp)
    80004304:	e84a                	sd	s2,16(sp)
    80004306:	1800                	addi	s0,sp,48
  int r = 0;

  if(f->readable == 0)
    80004308:	00854783          	lbu	a5,8(a0)
    8000430c:	cfd1                	beqz	a5,800043a8 <fileread+0xaa>
    8000430e:	ec26                	sd	s1,24(sp)
    80004310:	e44e                	sd	s3,8(sp)
    80004312:	84aa                	mv	s1,a0
    80004314:	892e                	mv	s2,a1
    80004316:	89b2                	mv	s3,a2
    return -1;

  if(f->type == FD_PIPE){
    80004318:	411c                	lw	a5,0(a0)
    8000431a:	4705                	li	a4,1
    8000431c:	04e78363          	beq	a5,a4,80004362 <fileread+0x64>
    r = piperead(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    80004320:	470d                	li	a4,3
    80004322:	04e78763          	beq	a5,a4,80004370 <fileread+0x72>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
      return -1;
    r = devsw[f->major].read(1, addr, n);
  } else if(f->type == FD_INODE){
    80004326:	4709                	li	a4,2
    80004328:	06e79a63          	bne	a5,a4,8000439c <fileread+0x9e>
    ilock(f->ip);
    8000432c:	6d08                	ld	a0,24(a0)
    8000432e:	87cff0ef          	jal	800033aa <ilock>
    if((r = readi(f->ip, 1, addr, f->off, n)) > 0)
    80004332:	874e                	mv	a4,s3
    80004334:	5094                	lw	a3,32(s1)
    80004336:	864a                	mv	a2,s2
    80004338:	4585                	li	a1,1
    8000433a:	6c88                	ld	a0,24(s1)
    8000433c:	c00ff0ef          	jal	8000373c <readi>
    80004340:	892a                	mv	s2,a0
    80004342:	00a05563          	blez	a0,8000434c <fileread+0x4e>
      f->off += r;
    80004346:	509c                	lw	a5,32(s1)
    80004348:	9fa9                	addw	a5,a5,a0
    8000434a:	d09c                	sw	a5,32(s1)
    iunlock(f->ip);
    8000434c:	6c88                	ld	a0,24(s1)
    8000434e:	90aff0ef          	jal	80003458 <iunlock>
    80004352:	64e2                	ld	s1,24(sp)
    80004354:	69a2                	ld	s3,8(sp)
  } else {
    panic("fileread");
  }

  return r;
}
    80004356:	854a                	mv	a0,s2
    80004358:	70a2                	ld	ra,40(sp)
    8000435a:	7402                	ld	s0,32(sp)
    8000435c:	6942                	ld	s2,16(sp)
    8000435e:	6145                	addi	sp,sp,48
    80004360:	8082                	ret
    r = piperead(f->pipe, addr, n);
    80004362:	6908                	ld	a0,16(a0)
    80004364:	3b0000ef          	jal	80004714 <piperead>
    80004368:	892a                	mv	s2,a0
    8000436a:	64e2                	ld	s1,24(sp)
    8000436c:	69a2                	ld	s3,8(sp)
    8000436e:	b7e5                	j	80004356 <fileread+0x58>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].read)
    80004370:	02451783          	lh	a5,36(a0)
    80004374:	03079693          	slli	a3,a5,0x30
    80004378:	92c1                	srli	a3,a3,0x30
    8000437a:	4725                	li	a4,9
    8000437c:	02d76963          	bltu	a4,a3,800043ae <fileread+0xb0>
    80004380:	0792                	slli	a5,a5,0x4
    80004382:	00026717          	auipc	a4,0x26
    80004386:	c2e70713          	addi	a4,a4,-978 # 80029fb0 <devsw>
    8000438a:	97ba                	add	a5,a5,a4
    8000438c:	639c                	ld	a5,0(a5)
    8000438e:	c78d                	beqz	a5,800043b8 <fileread+0xba>
    r = devsw[f->major].read(1, addr, n);
    80004390:	4505                	li	a0,1
    80004392:	9782                	jalr	a5
    80004394:	892a                	mv	s2,a0
    80004396:	64e2                	ld	s1,24(sp)
    80004398:	69a2                	ld	s3,8(sp)
    8000439a:	bf75                	j	80004356 <fileread+0x58>
    panic("fileread");
    8000439c:	00003517          	auipc	a0,0x3
    800043a0:	1dc50513          	addi	a0,a0,476 # 80007578 <etext+0x578>
    800043a4:	c80fc0ef          	jal	80000824 <panic>
    return -1;
    800043a8:	57fd                	li	a5,-1
    800043aa:	893e                	mv	s2,a5
    800043ac:	b76d                	j	80004356 <fileread+0x58>
      return -1;
    800043ae:	57fd                	li	a5,-1
    800043b0:	893e                	mv	s2,a5
    800043b2:	64e2                	ld	s1,24(sp)
    800043b4:	69a2                	ld	s3,8(sp)
    800043b6:	b745                	j	80004356 <fileread+0x58>
    800043b8:	57fd                	li	a5,-1
    800043ba:	893e                	mv	s2,a5
    800043bc:	64e2                	ld	s1,24(sp)
    800043be:	69a2                	ld	s3,8(sp)
    800043c0:	bf59                	j	80004356 <fileread+0x58>

00000000800043c2 <filewrite>:
int
filewrite(struct file *f, uint64 addr, int n)
{
  int r, ret = 0;

  if(f->writable == 0)
    800043c2:	00954783          	lbu	a5,9(a0)
    800043c6:	10078f63          	beqz	a5,800044e4 <filewrite+0x122>
{
    800043ca:	711d                	addi	sp,sp,-96
    800043cc:	ec86                	sd	ra,88(sp)
    800043ce:	e8a2                	sd	s0,80(sp)
    800043d0:	e0ca                	sd	s2,64(sp)
    800043d2:	f456                	sd	s5,40(sp)
    800043d4:	f05a                	sd	s6,32(sp)
    800043d6:	1080                	addi	s0,sp,96
    800043d8:	892a                	mv	s2,a0
    800043da:	8b2e                	mv	s6,a1
    800043dc:	8ab2                	mv	s5,a2
    return -1;

  if(f->type == FD_PIPE){
    800043de:	411c                	lw	a5,0(a0)
    800043e0:	4705                	li	a4,1
    800043e2:	02e78a63          	beq	a5,a4,80004416 <filewrite+0x54>
    ret = pipewrite(f->pipe, addr, n);
  } else if(f->type == FD_DEVICE){
    800043e6:	470d                	li	a4,3
    800043e8:	02e78b63          	beq	a5,a4,8000441e <filewrite+0x5c>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
      return -1;
    ret = devsw[f->major].write(1, addr, n);
  } else if(f->type == FD_INODE){
    800043ec:	4709                	li	a4,2
    800043ee:	0ce79f63          	bne	a5,a4,800044cc <filewrite+0x10a>
    800043f2:	f852                	sd	s4,48(sp)
    // the maximum log transaction size, including
    // i-node, indirect block, allocation blocks,
    // and 2 blocks of slop for non-aligned writes.
    int max = ((MAXOPBLOCKS-1-1-2) / 2) * BSIZE;
    int i = 0;
    while(i < n){
    800043f4:	0ac05a63          	blez	a2,800044a8 <filewrite+0xe6>
    800043f8:	e4a6                	sd	s1,72(sp)
    800043fa:	fc4e                	sd	s3,56(sp)
    800043fc:	ec5e                	sd	s7,24(sp)
    800043fe:	e862                	sd	s8,16(sp)
    80004400:	e466                	sd	s9,8(sp)
    int i = 0;
    80004402:	4a01                	li	s4,0
      int n1 = n - i;
      if(n1 > max)
    80004404:	6b85                	lui	s7,0x1
    80004406:	c00b8b93          	addi	s7,s7,-1024 # c00 <_entry-0x7ffff400>
    8000440a:	6785                	lui	a5,0x1
    8000440c:	c007879b          	addiw	a5,a5,-1024 # c00 <_entry-0x7ffff400>
    80004410:	8cbe                	mv	s9,a5
        n1 = max;

      begin_op();
      ilock(f->ip);
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004412:	4c05                	li	s8,1
    80004414:	a8ad                	j	8000448e <filewrite+0xcc>
    ret = pipewrite(f->pipe, addr, n);
    80004416:	6908                	ld	a0,16(a0)
    80004418:	204000ef          	jal	8000461c <pipewrite>
    8000441c:	a04d                	j	800044be <filewrite+0xfc>
    if(f->major < 0 || f->major >= NDEV || !devsw[f->major].write)
    8000441e:	02451783          	lh	a5,36(a0)
    80004422:	03079693          	slli	a3,a5,0x30
    80004426:	92c1                	srli	a3,a3,0x30
    80004428:	4725                	li	a4,9
    8000442a:	0ad76f63          	bltu	a4,a3,800044e8 <filewrite+0x126>
    8000442e:	0792                	slli	a5,a5,0x4
    80004430:	00026717          	auipc	a4,0x26
    80004434:	b8070713          	addi	a4,a4,-1152 # 80029fb0 <devsw>
    80004438:	97ba                	add	a5,a5,a4
    8000443a:	679c                	ld	a5,8(a5)
    8000443c:	cbc5                	beqz	a5,800044ec <filewrite+0x12a>
    ret = devsw[f->major].write(1, addr, n);
    8000443e:	4505                	li	a0,1
    80004440:	9782                	jalr	a5
    80004442:	a8b5                	j	800044be <filewrite+0xfc>
      if(n1 > max)
    80004444:	2981                	sext.w	s3,s3
      begin_op();
    80004446:	971ff0ef          	jal	80003db6 <begin_op>
      ilock(f->ip);
    8000444a:	01893503          	ld	a0,24(s2)
    8000444e:	f5dfe0ef          	jal	800033aa <ilock>
      if ((r = writei(f->ip, 1, addr + i, f->off, n1)) > 0)
    80004452:	874e                	mv	a4,s3
    80004454:	02092683          	lw	a3,32(s2)
    80004458:	016a0633          	add	a2,s4,s6
    8000445c:	85e2                	mv	a1,s8
    8000445e:	01893503          	ld	a0,24(s2)
    80004462:	bccff0ef          	jal	8000382e <writei>
    80004466:	84aa                	mv	s1,a0
    80004468:	00a05763          	blez	a0,80004476 <filewrite+0xb4>
        f->off += r;
    8000446c:	02092783          	lw	a5,32(s2)
    80004470:	9fa9                	addw	a5,a5,a0
    80004472:	02f92023          	sw	a5,32(s2)
      iunlock(f->ip);
    80004476:	01893503          	ld	a0,24(s2)
    8000447a:	fdffe0ef          	jal	80003458 <iunlock>
      end_op();
    8000447e:	9a9ff0ef          	jal	80003e26 <end_op>

      if(r != n1){
    80004482:	02999563          	bne	s3,s1,800044ac <filewrite+0xea>
        // error from writei
        break;
      }
      i += r;
    80004486:	01448a3b          	addw	s4,s1,s4
    while(i < n){
    8000448a:	015a5963          	bge	s4,s5,8000449c <filewrite+0xda>
      int n1 = n - i;
    8000448e:	414a87bb          	subw	a5,s5,s4
    80004492:	89be                	mv	s3,a5
      if(n1 > max)
    80004494:	fafbd8e3          	bge	s7,a5,80004444 <filewrite+0x82>
    80004498:	89e6                	mv	s3,s9
    8000449a:	b76d                	j	80004444 <filewrite+0x82>
    8000449c:	64a6                	ld	s1,72(sp)
    8000449e:	79e2                	ld	s3,56(sp)
    800044a0:	6be2                	ld	s7,24(sp)
    800044a2:	6c42                	ld	s8,16(sp)
    800044a4:	6ca2                	ld	s9,8(sp)
    800044a6:	a801                	j	800044b6 <filewrite+0xf4>
    int i = 0;
    800044a8:	4a01                	li	s4,0
    800044aa:	a031                	j	800044b6 <filewrite+0xf4>
    800044ac:	64a6                	ld	s1,72(sp)
    800044ae:	79e2                	ld	s3,56(sp)
    800044b0:	6be2                	ld	s7,24(sp)
    800044b2:	6c42                	ld	s8,16(sp)
    800044b4:	6ca2                	ld	s9,8(sp)
    }
    ret = (i == n ? n : -1);
    800044b6:	034a9d63          	bne	s5,s4,800044f0 <filewrite+0x12e>
    800044ba:	8556                	mv	a0,s5
    800044bc:	7a42                	ld	s4,48(sp)
  } else {
    panic("filewrite");
  }

  return ret;
}
    800044be:	60e6                	ld	ra,88(sp)
    800044c0:	6446                	ld	s0,80(sp)
    800044c2:	6906                	ld	s2,64(sp)
    800044c4:	7aa2                	ld	s5,40(sp)
    800044c6:	7b02                	ld	s6,32(sp)
    800044c8:	6125                	addi	sp,sp,96
    800044ca:	8082                	ret
    800044cc:	e4a6                	sd	s1,72(sp)
    800044ce:	fc4e                	sd	s3,56(sp)
    800044d0:	f852                	sd	s4,48(sp)
    800044d2:	ec5e                	sd	s7,24(sp)
    800044d4:	e862                	sd	s8,16(sp)
    800044d6:	e466                	sd	s9,8(sp)
    panic("filewrite");
    800044d8:	00003517          	auipc	a0,0x3
    800044dc:	0b050513          	addi	a0,a0,176 # 80007588 <etext+0x588>
    800044e0:	b44fc0ef          	jal	80000824 <panic>
    return -1;
    800044e4:	557d                	li	a0,-1
}
    800044e6:	8082                	ret
      return -1;
    800044e8:	557d                	li	a0,-1
    800044ea:	bfd1                	j	800044be <filewrite+0xfc>
    800044ec:	557d                	li	a0,-1
    800044ee:	bfc1                	j	800044be <filewrite+0xfc>
    ret = (i == n ? n : -1);
    800044f0:	557d                	li	a0,-1
    800044f2:	7a42                	ld	s4,48(sp)
    800044f4:	b7e9                	j	800044be <filewrite+0xfc>

00000000800044f6 <pipealloc>:
  int writeopen;  // write fd is still open
};

int
pipealloc(struct file **f0, struct file **f1)
{
    800044f6:	7179                	addi	sp,sp,-48
    800044f8:	f406                	sd	ra,40(sp)
    800044fa:	f022                	sd	s0,32(sp)
    800044fc:	ec26                	sd	s1,24(sp)
    800044fe:	e052                	sd	s4,0(sp)
    80004500:	1800                	addi	s0,sp,48
    80004502:	84aa                	mv	s1,a0
    80004504:	8a2e                	mv	s4,a1
  struct pipe *pi;

  pi = 0;
  *f0 = *f1 = 0;
    80004506:	0005b023          	sd	zero,0(a1)
    8000450a:	00053023          	sd	zero,0(a0)
  if((*f0 = filealloc()) == 0 || (*f1 = filealloc()) == 0)
    8000450e:	c29ff0ef          	jal	80004136 <filealloc>
    80004512:	e088                	sd	a0,0(s1)
    80004514:	c549                	beqz	a0,8000459e <pipealloc+0xa8>
    80004516:	c21ff0ef          	jal	80004136 <filealloc>
    8000451a:	00aa3023          	sd	a0,0(s4)
    8000451e:	cd25                	beqz	a0,80004596 <pipealloc+0xa0>
    80004520:	e84a                	sd	s2,16(sp)
    goto bad;
  if((pi = (struct pipe*)kalloc()) == 0)
    80004522:	e22fc0ef          	jal	80000b44 <kalloc>
    80004526:	892a                	mv	s2,a0
    80004528:	c12d                	beqz	a0,8000458a <pipealloc+0x94>
    8000452a:	e44e                	sd	s3,8(sp)
    goto bad;
  pi->readopen = 1;
    8000452c:	4985                	li	s3,1
    8000452e:	23352023          	sw	s3,544(a0)
  pi->writeopen = 1;
    80004532:	23352223          	sw	s3,548(a0)
  pi->nwrite = 0;
    80004536:	20052e23          	sw	zero,540(a0)
  pi->nread = 0;
    8000453a:	20052c23          	sw	zero,536(a0)
  initlock(&pi->lock, "pipe");
    8000453e:	00003597          	auipc	a1,0x3
    80004542:	05a58593          	addi	a1,a1,90 # 80007598 <etext+0x598>
    80004546:	e58fc0ef          	jal	80000b9e <initlock>
  (*f0)->type = FD_PIPE;
    8000454a:	609c                	ld	a5,0(s1)
    8000454c:	0137a023          	sw	s3,0(a5)
  (*f0)->readable = 1;
    80004550:	609c                	ld	a5,0(s1)
    80004552:	01378423          	sb	s3,8(a5)
  (*f0)->writable = 0;
    80004556:	609c                	ld	a5,0(s1)
    80004558:	000784a3          	sb	zero,9(a5)
  (*f0)->pipe = pi;
    8000455c:	609c                	ld	a5,0(s1)
    8000455e:	0127b823          	sd	s2,16(a5)
  (*f1)->type = FD_PIPE;
    80004562:	000a3783          	ld	a5,0(s4)
    80004566:	0137a023          	sw	s3,0(a5)
  (*f1)->readable = 0;
    8000456a:	000a3783          	ld	a5,0(s4)
    8000456e:	00078423          	sb	zero,8(a5)
  (*f1)->writable = 1;
    80004572:	000a3783          	ld	a5,0(s4)
    80004576:	013784a3          	sb	s3,9(a5)
  (*f1)->pipe = pi;
    8000457a:	000a3783          	ld	a5,0(s4)
    8000457e:	0127b823          	sd	s2,16(a5)
  return 0;
    80004582:	4501                	li	a0,0
    80004584:	6942                	ld	s2,16(sp)
    80004586:	69a2                	ld	s3,8(sp)
    80004588:	a01d                	j	800045ae <pipealloc+0xb8>

 bad:
  if(pi)
    kfree((char*)pi);
  if(*f0)
    8000458a:	6088                	ld	a0,0(s1)
    8000458c:	c119                	beqz	a0,80004592 <pipealloc+0x9c>
    8000458e:	6942                	ld	s2,16(sp)
    80004590:	a029                	j	8000459a <pipealloc+0xa4>
    80004592:	6942                	ld	s2,16(sp)
    80004594:	a029                	j	8000459e <pipealloc+0xa8>
    80004596:	6088                	ld	a0,0(s1)
    80004598:	c10d                	beqz	a0,800045ba <pipealloc+0xc4>
    fileclose(*f0);
    8000459a:	c41ff0ef          	jal	800041da <fileclose>
  if(*f1)
    8000459e:	000a3783          	ld	a5,0(s4)
    fileclose(*f1);
  return -1;
    800045a2:	557d                	li	a0,-1
  if(*f1)
    800045a4:	c789                	beqz	a5,800045ae <pipealloc+0xb8>
    fileclose(*f1);
    800045a6:	853e                	mv	a0,a5
    800045a8:	c33ff0ef          	jal	800041da <fileclose>
  return -1;
    800045ac:	557d                	li	a0,-1
}
    800045ae:	70a2                	ld	ra,40(sp)
    800045b0:	7402                	ld	s0,32(sp)
    800045b2:	64e2                	ld	s1,24(sp)
    800045b4:	6a02                	ld	s4,0(sp)
    800045b6:	6145                	addi	sp,sp,48
    800045b8:	8082                	ret
  return -1;
    800045ba:	557d                	li	a0,-1
    800045bc:	bfcd                	j	800045ae <pipealloc+0xb8>

00000000800045be <pipeclose>:

void
pipeclose(struct pipe *pi, int writable)
{
    800045be:	1101                	addi	sp,sp,-32
    800045c0:	ec06                	sd	ra,24(sp)
    800045c2:	e822                	sd	s0,16(sp)
    800045c4:	e426                	sd	s1,8(sp)
    800045c6:	e04a                	sd	s2,0(sp)
    800045c8:	1000                	addi	s0,sp,32
    800045ca:	84aa                	mv	s1,a0
    800045cc:	892e                	mv	s2,a1
  acquire(&pi->lock);
    800045ce:	e5afc0ef          	jal	80000c28 <acquire>
  if(writable){
    800045d2:	02090763          	beqz	s2,80004600 <pipeclose+0x42>
    pi->writeopen = 0;
    800045d6:	2204a223          	sw	zero,548(s1)
    wakeup(&pi->nread);
    800045da:	21848513          	addi	a0,s1,536
    800045de:	b39fd0ef          	jal	80002116 <wakeup>
  } else {
    pi->readopen = 0;
    wakeup(&pi->nwrite);
  }
  if(pi->readopen == 0 && pi->writeopen == 0){
    800045e2:	2204a783          	lw	a5,544(s1)
    800045e6:	e781                	bnez	a5,800045ee <pipeclose+0x30>
    800045e8:	2244a783          	lw	a5,548(s1)
    800045ec:	c38d                	beqz	a5,8000460e <pipeclose+0x50>
    release(&pi->lock);
    kfree((char*)pi);
  } else
    release(&pi->lock);
    800045ee:	8526                	mv	a0,s1
    800045f0:	eccfc0ef          	jal	80000cbc <release>
}
    800045f4:	60e2                	ld	ra,24(sp)
    800045f6:	6442                	ld	s0,16(sp)
    800045f8:	64a2                	ld	s1,8(sp)
    800045fa:	6902                	ld	s2,0(sp)
    800045fc:	6105                	addi	sp,sp,32
    800045fe:	8082                	ret
    pi->readopen = 0;
    80004600:	2204a023          	sw	zero,544(s1)
    wakeup(&pi->nwrite);
    80004604:	21c48513          	addi	a0,s1,540
    80004608:	b0ffd0ef          	jal	80002116 <wakeup>
    8000460c:	bfd9                	j	800045e2 <pipeclose+0x24>
    release(&pi->lock);
    8000460e:	8526                	mv	a0,s1
    80004610:	eacfc0ef          	jal	80000cbc <release>
    kfree((char*)pi);
    80004614:	8526                	mv	a0,s1
    80004616:	c46fc0ef          	jal	80000a5c <kfree>
    8000461a:	bfe9                	j	800045f4 <pipeclose+0x36>

000000008000461c <pipewrite>:

int
pipewrite(struct pipe *pi, uint64 addr, int n)
{
    8000461c:	7159                	addi	sp,sp,-112
    8000461e:	f486                	sd	ra,104(sp)
    80004620:	f0a2                	sd	s0,96(sp)
    80004622:	eca6                	sd	s1,88(sp)
    80004624:	e8ca                	sd	s2,80(sp)
    80004626:	e4ce                	sd	s3,72(sp)
    80004628:	e0d2                	sd	s4,64(sp)
    8000462a:	fc56                	sd	s5,56(sp)
    8000462c:	1880                	addi	s0,sp,112
    8000462e:	84aa                	mv	s1,a0
    80004630:	8aae                	mv	s5,a1
    80004632:	8a32                	mv	s4,a2
  int i = 0;
  struct proc *pr = myproc();
    80004634:	c12fd0ef          	jal	80001a46 <myproc>
    80004638:	89aa                	mv	s3,a0

  acquire(&pi->lock);
    8000463a:	8526                	mv	a0,s1
    8000463c:	decfc0ef          	jal	80000c28 <acquire>
  while(i < n){
    80004640:	0d405263          	blez	s4,80004704 <pipewrite+0xe8>
    80004644:	f85a                	sd	s6,48(sp)
    80004646:	f45e                	sd	s7,40(sp)
    80004648:	f062                	sd	s8,32(sp)
    8000464a:	ec66                	sd	s9,24(sp)
    8000464c:	e86a                	sd	s10,16(sp)
  int i = 0;
    8000464e:	4901                	li	s2,0
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
      wakeup(&pi->nread);
      sleep(&pi->nwrite, &pi->lock);
    } else {
      char ch;
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    80004650:	f9f40c13          	addi	s8,s0,-97
    80004654:	4b85                	li	s7,1
    80004656:	5b7d                	li	s6,-1
      wakeup(&pi->nread);
    80004658:	21848d13          	addi	s10,s1,536
      sleep(&pi->nwrite, &pi->lock);
    8000465c:	21c48c93          	addi	s9,s1,540
    80004660:	a82d                	j	8000469a <pipewrite+0x7e>
      release(&pi->lock);
    80004662:	8526                	mv	a0,s1
    80004664:	e58fc0ef          	jal	80000cbc <release>
      return -1;
    80004668:	597d                	li	s2,-1
    8000466a:	7b42                	ld	s6,48(sp)
    8000466c:	7ba2                	ld	s7,40(sp)
    8000466e:	7c02                	ld	s8,32(sp)
    80004670:	6ce2                	ld	s9,24(sp)
    80004672:	6d42                	ld	s10,16(sp)
  }
  wakeup(&pi->nread);
  release(&pi->lock);

  return i;
}
    80004674:	854a                	mv	a0,s2
    80004676:	70a6                	ld	ra,104(sp)
    80004678:	7406                	ld	s0,96(sp)
    8000467a:	64e6                	ld	s1,88(sp)
    8000467c:	6946                	ld	s2,80(sp)
    8000467e:	69a6                	ld	s3,72(sp)
    80004680:	6a06                	ld	s4,64(sp)
    80004682:	7ae2                	ld	s5,56(sp)
    80004684:	6165                	addi	sp,sp,112
    80004686:	8082                	ret
      wakeup(&pi->nread);
    80004688:	856a                	mv	a0,s10
    8000468a:	a8dfd0ef          	jal	80002116 <wakeup>
      sleep(&pi->nwrite, &pi->lock);
    8000468e:	85a6                	mv	a1,s1
    80004690:	8566                	mv	a0,s9
    80004692:	a39fd0ef          	jal	800020ca <sleep>
  while(i < n){
    80004696:	05495a63          	bge	s2,s4,800046ea <pipewrite+0xce>
    if(pi->readopen == 0 || killed(pr)){
    8000469a:	2204a783          	lw	a5,544(s1)
    8000469e:	d3f1                	beqz	a5,80004662 <pipewrite+0x46>
    800046a0:	854e                	mv	a0,s3
    800046a2:	c65fd0ef          	jal	80002306 <killed>
    800046a6:	fd55                	bnez	a0,80004662 <pipewrite+0x46>
    if(pi->nwrite == pi->nread + PIPESIZE){ //DOC: pipewrite-full
    800046a8:	2184a783          	lw	a5,536(s1)
    800046ac:	21c4a703          	lw	a4,540(s1)
    800046b0:	2007879b          	addiw	a5,a5,512
    800046b4:	fcf70ae3          	beq	a4,a5,80004688 <pipewrite+0x6c>
      if(copyin(pr->pagetable, &ch, addr + i, 1) == -1)
    800046b8:	86de                	mv	a3,s7
    800046ba:	01590633          	add	a2,s2,s5
    800046be:	85e2                	mv	a1,s8
    800046c0:	0509b503          	ld	a0,80(s3)
    800046c4:	9aafd0ef          	jal	8000186e <copyin>
    800046c8:	05650063          	beq	a0,s6,80004708 <pipewrite+0xec>
      pi->data[pi->nwrite++ % PIPESIZE] = ch;
    800046cc:	21c4a783          	lw	a5,540(s1)
    800046d0:	0017871b          	addiw	a4,a5,1
    800046d4:	20e4ae23          	sw	a4,540(s1)
    800046d8:	1ff7f793          	andi	a5,a5,511
    800046dc:	97a6                	add	a5,a5,s1
    800046de:	f9f44703          	lbu	a4,-97(s0)
    800046e2:	00e78c23          	sb	a4,24(a5)
      i++;
    800046e6:	2905                	addiw	s2,s2,1
    800046e8:	b77d                	j	80004696 <pipewrite+0x7a>
    800046ea:	7b42                	ld	s6,48(sp)
    800046ec:	7ba2                	ld	s7,40(sp)
    800046ee:	7c02                	ld	s8,32(sp)
    800046f0:	6ce2                	ld	s9,24(sp)
    800046f2:	6d42                	ld	s10,16(sp)
  wakeup(&pi->nread);
    800046f4:	21848513          	addi	a0,s1,536
    800046f8:	a1ffd0ef          	jal	80002116 <wakeup>
  release(&pi->lock);
    800046fc:	8526                	mv	a0,s1
    800046fe:	dbefc0ef          	jal	80000cbc <release>
  return i;
    80004702:	bf8d                	j	80004674 <pipewrite+0x58>
  int i = 0;
    80004704:	4901                	li	s2,0
    80004706:	b7fd                	j	800046f4 <pipewrite+0xd8>
    80004708:	7b42                	ld	s6,48(sp)
    8000470a:	7ba2                	ld	s7,40(sp)
    8000470c:	7c02                	ld	s8,32(sp)
    8000470e:	6ce2                	ld	s9,24(sp)
    80004710:	6d42                	ld	s10,16(sp)
    80004712:	b7cd                	j	800046f4 <pipewrite+0xd8>

0000000080004714 <piperead>:

int
piperead(struct pipe *pi, uint64 addr, int n)
{
    80004714:	711d                	addi	sp,sp,-96
    80004716:	ec86                	sd	ra,88(sp)
    80004718:	e8a2                	sd	s0,80(sp)
    8000471a:	e4a6                	sd	s1,72(sp)
    8000471c:	e0ca                	sd	s2,64(sp)
    8000471e:	fc4e                	sd	s3,56(sp)
    80004720:	f852                	sd	s4,48(sp)
    80004722:	f456                	sd	s5,40(sp)
    80004724:	1080                	addi	s0,sp,96
    80004726:	84aa                	mv	s1,a0
    80004728:	892e                	mv	s2,a1
    8000472a:	8ab2                	mv	s5,a2
  int i;
  struct proc *pr = myproc();
    8000472c:	b1afd0ef          	jal	80001a46 <myproc>
    80004730:	8a2a                	mv	s4,a0
  char ch;

  acquire(&pi->lock);
    80004732:	8526                	mv	a0,s1
    80004734:	cf4fc0ef          	jal	80000c28 <acquire>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004738:	2184a703          	lw	a4,536(s1)
    8000473c:	21c4a783          	lw	a5,540(s1)
    if(killed(pr)){
      release(&pi->lock);
      return -1;
    }
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004740:	21848993          	addi	s3,s1,536
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    80004744:	02f71763          	bne	a4,a5,80004772 <piperead+0x5e>
    80004748:	2244a783          	lw	a5,548(s1)
    8000474c:	cf85                	beqz	a5,80004784 <piperead+0x70>
    if(killed(pr)){
    8000474e:	8552                	mv	a0,s4
    80004750:	bb7fd0ef          	jal	80002306 <killed>
    80004754:	e11d                	bnez	a0,8000477a <piperead+0x66>
    sleep(&pi->nread, &pi->lock); //DOC: piperead-sleep
    80004756:	85a6                	mv	a1,s1
    80004758:	854e                	mv	a0,s3
    8000475a:	971fd0ef          	jal	800020ca <sleep>
  while(pi->nread == pi->nwrite && pi->writeopen){  //DOC: pipe-empty
    8000475e:	2184a703          	lw	a4,536(s1)
    80004762:	21c4a783          	lw	a5,540(s1)
    80004766:	fef701e3          	beq	a4,a5,80004748 <piperead+0x34>
    8000476a:	f05a                	sd	s6,32(sp)
    8000476c:	ec5e                	sd	s7,24(sp)
    8000476e:	e862                	sd	s8,16(sp)
    80004770:	a829                	j	8000478a <piperead+0x76>
    80004772:	f05a                	sd	s6,32(sp)
    80004774:	ec5e                	sd	s7,24(sp)
    80004776:	e862                	sd	s8,16(sp)
    80004778:	a809                	j	8000478a <piperead+0x76>
      release(&pi->lock);
    8000477a:	8526                	mv	a0,s1
    8000477c:	d40fc0ef          	jal	80000cbc <release>
      return -1;
    80004780:	59fd                	li	s3,-1
    80004782:	a0a5                	j	800047ea <piperead+0xd6>
    80004784:	f05a                	sd	s6,32(sp)
    80004786:	ec5e                	sd	s7,24(sp)
    80004788:	e862                	sd	s8,16(sp)
  }
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    8000478a:	4981                	li	s3,0
    if(pi->nread == pi->nwrite)
      break;
    ch = pi->data[pi->nread % PIPESIZE];
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    8000478c:	faf40c13          	addi	s8,s0,-81
    80004790:	4b85                	li	s7,1
    80004792:	5b7d                	li	s6,-1
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    80004794:	05505163          	blez	s5,800047d6 <piperead+0xc2>
    if(pi->nread == pi->nwrite)
    80004798:	2184a783          	lw	a5,536(s1)
    8000479c:	21c4a703          	lw	a4,540(s1)
    800047a0:	02f70b63          	beq	a4,a5,800047d6 <piperead+0xc2>
    ch = pi->data[pi->nread % PIPESIZE];
    800047a4:	1ff7f793          	andi	a5,a5,511
    800047a8:	97a6                	add	a5,a5,s1
    800047aa:	0187c783          	lbu	a5,24(a5)
    800047ae:	faf407a3          	sb	a5,-81(s0)
    if(copyout(pr->pagetable, addr + i, &ch, 1) == -1) {
    800047b2:	86de                	mv	a3,s7
    800047b4:	8662                	mv	a2,s8
    800047b6:	85ca                	mv	a1,s2
    800047b8:	050a3503          	ld	a0,80(s4)
    800047bc:	ff5fc0ef          	jal	800017b0 <copyout>
    800047c0:	03650f63          	beq	a0,s6,800047fe <piperead+0xea>
      if(i == 0)
        i = -1;
      break;
    }
    pi->nread++;
    800047c4:	2184a783          	lw	a5,536(s1)
    800047c8:	2785                	addiw	a5,a5,1
    800047ca:	20f4ac23          	sw	a5,536(s1)
  for(i = 0; i < n; i++){  //DOC: piperead-copy
    800047ce:	2985                	addiw	s3,s3,1
    800047d0:	0905                	addi	s2,s2,1
    800047d2:	fd3a93e3          	bne	s5,s3,80004798 <piperead+0x84>
  }
  wakeup(&pi->nwrite);  //DOC: piperead-wakeup
    800047d6:	21c48513          	addi	a0,s1,540
    800047da:	93dfd0ef          	jal	80002116 <wakeup>
  release(&pi->lock);
    800047de:	8526                	mv	a0,s1
    800047e0:	cdcfc0ef          	jal	80000cbc <release>
    800047e4:	7b02                	ld	s6,32(sp)
    800047e6:	6be2                	ld	s7,24(sp)
    800047e8:	6c42                	ld	s8,16(sp)
  return i;
}
    800047ea:	854e                	mv	a0,s3
    800047ec:	60e6                	ld	ra,88(sp)
    800047ee:	6446                	ld	s0,80(sp)
    800047f0:	64a6                	ld	s1,72(sp)
    800047f2:	6906                	ld	s2,64(sp)
    800047f4:	79e2                	ld	s3,56(sp)
    800047f6:	7a42                	ld	s4,48(sp)
    800047f8:	7aa2                	ld	s5,40(sp)
    800047fa:	6125                	addi	sp,sp,96
    800047fc:	8082                	ret
      if(i == 0)
    800047fe:	fc099ce3          	bnez	s3,800047d6 <piperead+0xc2>
        i = -1;
    80004802:	89aa                	mv	s3,a0
    80004804:	bfc9                	j	800047d6 <piperead+0xc2>

0000000080004806 <flags2perm>:

//static int loadseg(pde_t *, uint64, struct inode *, uint, uint);

// map ELF permissions to PTE permission bits.
int flags2perm(int flags)
{
    80004806:	1141                	addi	sp,sp,-16
    80004808:	e406                	sd	ra,8(sp)
    8000480a:	e022                	sd	s0,0(sp)
    8000480c:	0800                	addi	s0,sp,16
    8000480e:	87aa                	mv	a5,a0
    int perm = 0;
    if(flags & 0x1)
    80004810:	0035151b          	slliw	a0,a0,0x3
    80004814:	8921                	andi	a0,a0,8
      perm = PTE_X;
    if(flags & 0x2) 
    80004816:	8b89                	andi	a5,a5,2
    80004818:	c399                	beqz	a5,8000481e <flags2perm+0x18>
      perm |= PTE_W;
    8000481a:	00456513          	ori	a0,a0,4
    return perm;
}
    8000481e:	60a2                	ld	ra,8(sp)
    80004820:	6402                	ld	s0,0(sp)
    80004822:	0141                	addi	sp,sp,16
    80004824:	8082                	ret

0000000080004826 <kexec>:
//
// the implementation of the exec() system call
//
int
kexec(char *path, char **argv)
{
    80004826:	7141                	addi	sp,sp,-496
    80004828:	f786                	sd	ra,488(sp)
    8000482a:	f3a2                	sd	s0,480(sp)
    8000482c:	efa6                	sd	s1,472(sp)
    8000482e:	ebca                	sd	s2,464(sp)
    80004830:	f75e                	sd	s7,424(sp)
    80004832:	ef66                	sd	s9,408(sp)
    80004834:	1b80                	addi	s0,sp,496
    80004836:	84aa                	mv	s1,a0
    80004838:	8caa                	mv	s9,a0
    8000483a:	8bae                	mv	s7,a1
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase, oldsz = 0;
  struct elfhdr elf;
  struct inode *ip;
  struct proghdr ph;
  pagetable_t pagetable = 0, oldpagetable = 0;
  struct proc *p = myproc();
    8000483c:	a0afd0ef          	jal	80001a46 <myproc>
    80004840:	892a                	mv	s2,a0

  begin_op();
    80004842:	d74ff0ef          	jal	80003db6 <begin_op>

  // Open the executable file.
  if((ip = namei(path)) == 0){
    80004846:	8526                	mv	a0,s1
    80004848:	b90ff0ef          	jal	80003bd8 <namei>
    8000484c:	c539                	beqz	a0,8000489a <kexec+0x74>
    8000484e:	84aa                	mv	s1,a0
    end_op();
    return -1;
  }
  ilock(ip);
    80004850:	b5bfe0ef          	jal	800033aa <ilock>

  // Read the ELF header.
  if(readi(ip, 0, (uint64)&elf, 0, sizeof(elf)) != sizeof(elf))
    80004854:	04000713          	li	a4,64
    80004858:	4681                	li	a3,0
    8000485a:	e5040613          	addi	a2,s0,-432
    8000485e:	4581                	li	a1,0
    80004860:	8526                	mv	a0,s1
    80004862:	edbfe0ef          	jal	8000373c <readi>
    80004866:	04000793          	li	a5,64
    8000486a:	00f51a63          	bne	a0,a5,8000487e <kexec+0x58>
    goto bad;

  // Is this really an ELF file?
  if(elf.magic != ELF_MAGIC)
    8000486e:	e5042703          	lw	a4,-432(s0)
    80004872:	464c47b7          	lui	a5,0x464c4
    80004876:	57f78793          	addi	a5,a5,1407 # 464c457f <_entry-0x39b3ba81>
    8000487a:	02f70463          	beq	a4,a5,800048a2 <kexec+0x7c>
      p->sz = oldsz;
    }
    proc_freepagetable(pagetable, sz);
  }
  if(ip){
    iunlockput(ip);
    8000487e:	8526                	mv	a0,s1
    80004880:	d37fe0ef          	jal	800035b6 <iunlockput>
    end_op();
    80004884:	da2ff0ef          	jal	80003e26 <end_op>
  }
  return -1;
    80004888:	557d                	li	a0,-1
}
    8000488a:	70be                	ld	ra,488(sp)
    8000488c:	741e                	ld	s0,480(sp)
    8000488e:	64fe                	ld	s1,472(sp)
    80004890:	695e                	ld	s2,464(sp)
    80004892:	7bba                	ld	s7,424(sp)
    80004894:	6cfa                	ld	s9,408(sp)
    80004896:	617d                	addi	sp,sp,496
    80004898:	8082                	ret
    end_op();
    8000489a:	d8cff0ef          	jal	80003e26 <end_op>
    return -1;
    8000489e:	557d                	li	a0,-1
    800048a0:	b7ed                	j	8000488a <kexec+0x64>
    800048a2:	eb6a                	sd	s10,400(sp)
  if((pagetable = proc_pagetable(p)) == 0)
    800048a4:	854a                	mv	a0,s2
    800048a6:	aaafd0ef          	jal	80001b50 <proc_pagetable>
    800048aa:	8d2a                	mv	s10,a0
    800048ac:	24050763          	beqz	a0,80004afa <kexec+0x2d4>
    800048b0:	e7ce                	sd	s3,456(sp)
    800048b2:	e3d2                	sd	s4,448(sp)
    800048b4:	ff56                	sd	s5,440(sp)
    800048b6:	fb5a                	sd	s6,432(sp)
    800048b8:	f362                	sd	s8,416(sp)
  p->nsegs = 0;
    800048ba:	3e092023          	sw	zero,992(s2)
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800048be:	e8845783          	lhu	a5,-376(s0)
    800048c2:	10078463          	beqz	a5,800049ca <kexec+0x1a4>
    800048c6:	e7042683          	lw	a3,-400(s0)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase, oldsz = 0;
    800048ca:	4c01                	li	s8,0
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800048cc:	4981                	li	s3,0
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800048ce:	03800a13          	li	s4,56
    if(ph.vaddr % PGSIZE != 0)
    800048d2:	6785                	lui	a5,0x1
    800048d4:	17fd                	addi	a5,a5,-1 # fff <_entry-0x7ffff001>
    800048d6:	8b3e                	mv	s6,a5
    800048d8:	a801                	j	800048e8 <kexec+0xc2>
  for(i=0, off=elf.phoff; i<elf.phnum; i++, off+=sizeof(ph)){
    800048da:	2985                	addiw	s3,s3,1
    800048dc:	038a869b          	addiw	a3,s5,56
    800048e0:	e8845783          	lhu	a5,-376(s0)
    800048e4:	08f9d063          	bge	s3,a5,80004964 <kexec+0x13e>
    if(readi(ip, 0, (uint64)&ph, off, sizeof(ph)) != sizeof(ph))
    800048e8:	8ab6                	mv	s5,a3
    800048ea:	8752                	mv	a4,s4
    800048ec:	e1840613          	addi	a2,s0,-488
    800048f0:	4581                	li	a1,0
    800048f2:	8526                	mv	a0,s1
    800048f4:	e49fe0ef          	jal	8000373c <readi>
    800048f8:	21451e63          	bne	a0,s4,80004b14 <kexec+0x2ee>
    if(ph.type != ELF_PROG_LOAD)
    800048fc:	e1842783          	lw	a5,-488(s0)
    80004900:	4705                	li	a4,1
    80004902:	fce79ce3          	bne	a5,a4,800048da <kexec+0xb4>
    if(ph.memsz < ph.filesz)
    80004906:	e4043603          	ld	a2,-448(s0)
    8000490a:	e3843503          	ld	a0,-456(s0)
    8000490e:	20a66363          	bltu	a2,a0,80004b14 <kexec+0x2ee>
    if(ph.vaddr + ph.memsz < ph.vaddr)
    80004912:	e2843683          	ld	a3,-472(s0)
    80004916:	00d605b3          	add	a1,a2,a3
    8000491a:	1ed5ed63          	bltu	a1,a3,80004b14 <kexec+0x2ee>
    if(ph.vaddr % PGSIZE != 0)
    8000491e:	0166f7b3          	and	a5,a3,s6
    80004922:	1e079963          	bnez	a5,80004b14 <kexec+0x2ee>
    if(p->nsegs >= 16)
    80004926:	3e092703          	lw	a4,992(s2)
    8000492a:	47bd                	li	a5,15
    8000492c:	1ee7c463          	blt	a5,a4,80004b14 <kexec+0x2ee>
    p->segs[p->nsegs].vaddr = ph.vaddr;
    80004930:	00271793          	slli	a5,a4,0x2
    80004934:	97ba                	add	a5,a5,a4
    80004936:	078e                	slli	a5,a5,0x3
    80004938:	97ca                	add	a5,a5,s2
    8000493a:	16d7b023          	sd	a3,352(a5)
    p->segs[p->nsegs].filesz = ph.filesz;
    8000493e:	16a7b423          	sd	a0,360(a5)
    p->segs[p->nsegs].memsz = ph.memsz;
    80004942:	16c7b823          	sd	a2,368(a5)
    p->segs[p->nsegs].off = ph.off;
    80004946:	e2043683          	ld	a3,-480(s0)
    8000494a:	16d7bc23          	sd	a3,376(a5)
    p->segs[p->nsegs].flags = ph.flags;
    8000494e:	e1c42683          	lw	a3,-484(s0)
    80004952:	18d7a023          	sw	a3,384(a5)
    p->nsegs++;
    80004956:	2705                	addiw	a4,a4,1
    80004958:	3ee92023          	sw	a4,992(s2)
    if(ph.vaddr + ph.memsz > sz)
    8000495c:	f6bc7fe3          	bgeu	s8,a1,800048da <kexec+0xb4>
    80004960:	8c2e                	mv	s8,a1
    80004962:	bfa5                	j	800048da <kexec+0xb4>
    80004964:	e76e                	sd	s11,392(sp)
  p->elf = idup(ip);
    80004966:	8526                	mv	a0,s1
    80004968:	a0dfe0ef          	jal	80003374 <idup>
    8000496c:	14a93c23          	sd	a0,344(s2)
  iunlockput(ip);
    80004970:	8526                	mv	a0,s1
    80004972:	c45fe0ef          	jal	800035b6 <iunlockput>
  end_op();
    80004976:	cb0ff0ef          	jal	80003e26 <end_op>
  p = myproc();
    8000497a:	8ccfd0ef          	jal	80001a46 <myproc>
    8000497e:	892a                	mv	s2,a0
  sz = PGROUNDUP(sz);
    80004980:	6705                	lui	a4,0x1
    80004982:	fff70793          	addi	a5,a4,-1 # fff <_entry-0x7ffff001>
    80004986:	97e2                	add	a5,a5,s8
    80004988:	76fd                	lui	a3,0xfffff
    8000498a:	8ff5                	and	a5,a5,a3
    8000498c:	84be                	mv	s1,a5
    8000498e:	8c3e                	mv	s8,a5
  if((sz1 = uvmalloc(pagetable, base, base + PGSIZE, PTE_W)) == 0)
    80004990:	00e789b3          	add	s3,a5,a4
    80004994:	8dce                	mv	s11,s3
    80004996:	4691                	li	a3,4
    80004998:	864e                	mv	a2,s3
    8000499a:	85be                	mv	a1,a5
    8000499c:	856a                	mv	a0,s10
    8000499e:	95ffc0ef          	jal	800012fc <uvmalloc>
    800049a2:	8a2a                	mv	s4,a0
  pagetable_t pagetable = 0, oldpagetable = 0;
    800049a4:	4a81                	li	s5,0
  if((sz1 = uvmalloc(pagetable, base, base + PGSIZE, PTE_W)) == 0)
    800049a6:	e50d                	bnez	a0,800049d0 <kexec+0x1aa>
    if(p->pagetable == pagetable) {
    800049a8:	05093783          	ld	a5,80(s2)
    800049ac:	12fd0d63          	beq	s10,a5,80004ae6 <kexec+0x2c0>
    proc_freepagetable(pagetable, sz);
    800049b0:	85e2                	mv	a1,s8
    800049b2:	856a                	mv	a0,s10
    800049b4:	a20fd0ef          	jal	80001bd4 <proc_freepagetable>
  return -1;
    800049b8:	557d                	li	a0,-1
    800049ba:	69be                	ld	s3,456(sp)
    800049bc:	6a1e                	ld	s4,448(sp)
    800049be:	7afa                	ld	s5,440(sp)
    800049c0:	7b5a                	ld	s6,432(sp)
    800049c2:	7c1a                	ld	s8,416(sp)
    800049c4:	6d5a                	ld	s10,400(sp)
    800049c6:	6dba                	ld	s11,392(sp)
    800049c8:	b5c9                	j	8000488a <kexec+0x64>
    800049ca:	e76e                	sd	s11,392(sp)
  uint64 argc, sz = 0, sp, ustack[MAXARG], stackbase, oldsz = 0;
    800049cc:	4c01                	li	s8,0
    800049ce:	bf61                	j	80004966 <kexec+0x140>
  uvmclear(pagetable, base);
    800049d0:	85a6                	mv	a1,s1
    800049d2:	856a                	mv	a0,s10
    800049d4:	afbfc0ef          	jal	800014ce <uvmclear>
  sp = base + (USERSTACK+1)*PGSIZE;
    800049d8:	6789                	lui	a5,0x2
    800049da:	97a6                	add	a5,a5,s1
    800049dc:	8c3e                	mv	s8,a5
  p->stackbase = stackbase;
    800049de:	3f393423          	sd	s3,1000(s2)
  oldpagetable = p->pagetable;
    800049e2:	05093a83          	ld	s5,80(s2)
  oldsz = p->sz;
    800049e6:	04893a03          	ld	s4,72(s2)
  p->pagetable = pagetable;
    800049ea:	05a93823          	sd	s10,80(s2)
  p->sz = sz;
    800049ee:	04f93423          	sd	a5,72(s2)
  for(argc = 0; argv[argc]; argc++) {
    800049f2:	000bb503          	ld	a0,0(s7)
  sp = base + (USERSTACK+1)*PGSIZE;
    800049f6:	89be                	mv	s3,a5
  for(argc = 0; argv[argc]; argc++) {
    800049f8:	4481                	li	s1,0
    800049fa:	c939                	beqz	a0,80004a50 <kexec+0x22a>
    sp -= strlen(argv[argc]) + 1;
    800049fc:	c86fc0ef          	jal	80000e82 <strlen>
    80004a00:	2505                	addiw	a0,a0,1
    80004a02:	40a98533          	sub	a0,s3,a0
    sp -= sp % 16; // riscv sp must be 16-byte aligned
    80004a06:	ff057993          	andi	s3,a0,-16
    if(sp < stackbase)
    80004a0a:	f9b9efe3          	bltu	s3,s11,800049a8 <kexec+0x182>
    if(copyout(pagetable, sp, argv[argc], strlen(argv[argc]) + 1) < 0)
    80004a0e:	000bb783          	ld	a5,0(s7)
    80004a12:	8b3e                	mv	s6,a5
    80004a14:	853e                	mv	a0,a5
    80004a16:	c6cfc0ef          	jal	80000e82 <strlen>
    80004a1a:	0015069b          	addiw	a3,a0,1
    80004a1e:	865a                	mv	a2,s6
    80004a20:	85ce                	mv	a1,s3
    80004a22:	856a                	mv	a0,s10
    80004a24:	d8dfc0ef          	jal	800017b0 <copyout>
    80004a28:	f80540e3          	bltz	a0,800049a8 <kexec+0x182>
    ustack[argc] = sp;
    80004a2c:	00349793          	slli	a5,s1,0x3
    80004a30:	e9040713          	addi	a4,s0,-368
    80004a34:	97ba                	add	a5,a5,a4
    80004a36:	0137b023          	sd	s3,0(a5) # 2000 <_entry-0x7fffe000>
  for(argc = 0; argv[argc]; argc++) {
    80004a3a:	0485                	addi	s1,s1,1
    80004a3c:	008b8793          	addi	a5,s7,8
    80004a40:	8bbe                	mv	s7,a5
    80004a42:	6388                	ld	a0,0(a5)
    80004a44:	c511                	beqz	a0,80004a50 <kexec+0x22a>
    if(argc >= MAXARG)
    80004a46:	02000793          	li	a5,32
    80004a4a:	faf499e3          	bne	s1,a5,800049fc <kexec+0x1d6>
    80004a4e:	bfa9                	j	800049a8 <kexec+0x182>
  ustack[argc] = 0;
    80004a50:	00349793          	slli	a5,s1,0x3
    80004a54:	fc078793          	addi	a5,a5,-64
    80004a58:	fd040713          	addi	a4,s0,-48
    80004a5c:	97ba                	add	a5,a5,a4
    80004a5e:	f007b023          	sd	zero,-256(a5)
  sp -= (argc+1) * sizeof(uint64);
    80004a62:	00349693          	slli	a3,s1,0x3
    80004a66:	06a1                	addi	a3,a3,8 # fffffffffffff008 <end+0xffffffff7ffd3ec0>
    80004a68:	40d989b3          	sub	s3,s3,a3
  sp -= sp % 16;
    80004a6c:	ff09f993          	andi	s3,s3,-16
  if(sp < stackbase)
    80004a70:	f3b9ece3          	bltu	s3,s11,800049a8 <kexec+0x182>
  if(copyout(pagetable, sp, (char *)ustack, (argc+1)*sizeof(uint64)) < 0)
    80004a74:	e9040613          	addi	a2,s0,-368
    80004a78:	85ce                	mv	a1,s3
    80004a7a:	856a                	mv	a0,s10
    80004a7c:	d35fc0ef          	jal	800017b0 <copyout>
    80004a80:	f20544e3          	bltz	a0,800049a8 <kexec+0x182>
  p->trapframe->a1 = sp;
    80004a84:	05893783          	ld	a5,88(s2)
    80004a88:	0737bc23          	sd	s3,120(a5)
  for(last=s=path; *s; s++)
    80004a8c:	000cc703          	lbu	a4,0(s9)
    80004a90:	cf11                	beqz	a4,80004aac <kexec+0x286>
    80004a92:	001c8793          	addi	a5,s9,1
    if(*s == '/')
    80004a96:	02f00693          	li	a3,47
    80004a9a:	a029                	j	80004aa4 <kexec+0x27e>
  for(last=s=path; *s; s++)
    80004a9c:	0785                	addi	a5,a5,1
    80004a9e:	fff7c703          	lbu	a4,-1(a5)
    80004aa2:	c709                	beqz	a4,80004aac <kexec+0x286>
    if(*s == '/')
    80004aa4:	fed71ce3          	bne	a4,a3,80004a9c <kexec+0x276>
      last = s+1;
    80004aa8:	8cbe                	mv	s9,a5
    80004aaa:	bfcd                	j	80004a9c <kexec+0x276>
  safestrcpy(p->name, last, sizeof(p->name));
    80004aac:	4641                	li	a2,16
    80004aae:	85e6                	mv	a1,s9
    80004ab0:	3f090513          	addi	a0,s2,1008
    80004ab4:	b98fc0ef          	jal	80000e4c <safestrcpy>
  p->trapframe->epc = elf.entry;  // initial program counter = ulib.c:start()
    80004ab8:	05893783          	ld	a5,88(s2)
    80004abc:	e6843703          	ld	a4,-408(s0)
    80004ac0:	ef98                	sd	a4,24(a5)
  p->trapframe->sp = sp; // initial stack pointer
    80004ac2:	05893783          	ld	a5,88(s2)
    80004ac6:	0337b823          	sd	s3,48(a5)
  proc_freepagetable(oldpagetable, oldsz);
    80004aca:	85d2                	mv	a1,s4
    80004acc:	8556                	mv	a0,s5
    80004ace:	906fd0ef          	jal	80001bd4 <proc_freepagetable>
  return argc; // this ends up in a0, the first argument to main(argc, argv)
    80004ad2:	0004851b          	sext.w	a0,s1
    80004ad6:	69be                	ld	s3,456(sp)
    80004ad8:	6a1e                	ld	s4,448(sp)
    80004ada:	7afa                	ld	s5,440(sp)
    80004adc:	7b5a                	ld	s6,432(sp)
    80004ade:	7c1a                	ld	s8,416(sp)
    80004ae0:	6d5a                	ld	s10,400(sp)
    80004ae2:	6dba                	ld	s11,392(sp)
    80004ae4:	b35d                	j	8000488a <kexec+0x64>
    if(p->pagetable == pagetable) {
    80004ae6:	4481                	li	s1,0
    80004ae8:	6dba                	ld	s11,392(sp)
    80004aea:	a81d                	j	80004b20 <kexec+0x2fa>
    80004aec:	69be                	ld	s3,456(sp)
    80004aee:	6a1e                	ld	s4,448(sp)
    80004af0:	7afa                	ld	s5,440(sp)
    80004af2:	7b5a                	ld	s6,432(sp)
    80004af4:	7c1a                	ld	s8,416(sp)
    80004af6:	6d5a                	ld	s10,400(sp)
    80004af8:	b359                	j	8000487e <kexec+0x58>
    80004afa:	6d5a                	ld	s10,400(sp)
    80004afc:	b349                	j	8000487e <kexec+0x58>
    proc_freepagetable(pagetable, sz);
    80004afe:	85e2                	mv	a1,s8
    80004b00:	856a                	mv	a0,s10
    80004b02:	8d2fd0ef          	jal	80001bd4 <proc_freepagetable>
  if(ip){
    80004b06:	69be                	ld	s3,456(sp)
    80004b08:	6a1e                	ld	s4,448(sp)
    80004b0a:	7afa                	ld	s5,440(sp)
    80004b0c:	7b5a                	ld	s6,432(sp)
    80004b0e:	7c1a                	ld	s8,416(sp)
    80004b10:	6d5a                	ld	s10,400(sp)
    80004b12:	b3b5                	j	8000487e <kexec+0x58>
    if(p->pagetable == pagetable) {
    80004b14:	05093783          	ld	a5,80(s2)
    80004b18:	4a81                	li	s5,0
    80004b1a:	4a01                	li	s4,0
    80004b1c:	fefd11e3          	bne	s10,a5,80004afe <kexec+0x2d8>
      p->pagetable = oldpagetable;
    80004b20:	05593823          	sd	s5,80(s2)
      p->sz = oldsz;
    80004b24:	05493423          	sd	s4,72(s2)
    proc_freepagetable(pagetable, sz);
    80004b28:	85e2                	mv	a1,s8
    80004b2a:	856a                	mv	a0,s10
    80004b2c:	8a8fd0ef          	jal	80001bd4 <proc_freepagetable>
  return -1;
    80004b30:	557d                	li	a0,-1
  if(ip){
    80004b32:	fccd                	bnez	s1,80004aec <kexec+0x2c6>
    80004b34:	69be                	ld	s3,456(sp)
    80004b36:	6a1e                	ld	s4,448(sp)
    80004b38:	7afa                	ld	s5,440(sp)
    80004b3a:	7b5a                	ld	s6,432(sp)
    80004b3c:	7c1a                	ld	s8,416(sp)
    80004b3e:	6d5a                	ld	s10,400(sp)
    80004b40:	b3a9                	j	8000488a <kexec+0x64>

0000000080004b42 <argfd>:

// Fetch the nth word-sized system call argument as a file descriptor
// and return both the descriptor and the corresponding struct file.
static int
argfd(int n, int *pfd, struct file **pf)
{
    80004b42:	7179                	addi	sp,sp,-48
    80004b44:	f406                	sd	ra,40(sp)
    80004b46:	f022                	sd	s0,32(sp)
    80004b48:	ec26                	sd	s1,24(sp)
    80004b4a:	e84a                	sd	s2,16(sp)
    80004b4c:	1800                	addi	s0,sp,48
    80004b4e:	892e                	mv	s2,a1
    80004b50:	84b2                	mv	s1,a2
  int fd;
  struct file *f;

  argint(n, &fd);
    80004b52:	fdc40593          	addi	a1,s0,-36
    80004b56:	e8bfd0ef          	jal	800029e0 <argint>
  if(fd < 0 || fd >= NOFILE || (f=myproc()->ofile[fd]) == 0)
    80004b5a:	fdc42703          	lw	a4,-36(s0)
    80004b5e:	47bd                	li	a5,15
    80004b60:	02e7ea63          	bltu	a5,a4,80004b94 <argfd+0x52>
    80004b64:	ee3fc0ef          	jal	80001a46 <myproc>
    80004b68:	fdc42703          	lw	a4,-36(s0)
    80004b6c:	00371793          	slli	a5,a4,0x3
    80004b70:	0d078793          	addi	a5,a5,208
    80004b74:	953e                	add	a0,a0,a5
    80004b76:	611c                	ld	a5,0(a0)
    80004b78:	c385                	beqz	a5,80004b98 <argfd+0x56>
    return -1;
  if(pfd)
    80004b7a:	00090463          	beqz	s2,80004b82 <argfd+0x40>
    *pfd = fd;
    80004b7e:	00e92023          	sw	a4,0(s2)
  if(pf)
    *pf = f;
  return 0;
    80004b82:	4501                	li	a0,0
  if(pf)
    80004b84:	c091                	beqz	s1,80004b88 <argfd+0x46>
    *pf = f;
    80004b86:	e09c                	sd	a5,0(s1)
}
    80004b88:	70a2                	ld	ra,40(sp)
    80004b8a:	7402                	ld	s0,32(sp)
    80004b8c:	64e2                	ld	s1,24(sp)
    80004b8e:	6942                	ld	s2,16(sp)
    80004b90:	6145                	addi	sp,sp,48
    80004b92:	8082                	ret
    return -1;
    80004b94:	557d                	li	a0,-1
    80004b96:	bfcd                	j	80004b88 <argfd+0x46>
    80004b98:	557d                	li	a0,-1
    80004b9a:	b7fd                	j	80004b88 <argfd+0x46>

0000000080004b9c <fdalloc>:

// Allocate a file descriptor for the given file.
// Takes over file reference from caller on success.
static int
fdalloc(struct file *f)
{
    80004b9c:	1101                	addi	sp,sp,-32
    80004b9e:	ec06                	sd	ra,24(sp)
    80004ba0:	e822                	sd	s0,16(sp)
    80004ba2:	e426                	sd	s1,8(sp)
    80004ba4:	1000                	addi	s0,sp,32
    80004ba6:	84aa                	mv	s1,a0
  int fd;
  struct proc *p = myproc();
    80004ba8:	e9ffc0ef          	jal	80001a46 <myproc>
    80004bac:	862a                	mv	a2,a0

  for(fd = 0; fd < NOFILE; fd++){
    80004bae:	0d050793          	addi	a5,a0,208
    80004bb2:	4501                	li	a0,0
    80004bb4:	46c1                	li	a3,16
    if(p->ofile[fd] == 0){
    80004bb6:	6398                	ld	a4,0(a5)
    80004bb8:	cb19                	beqz	a4,80004bce <fdalloc+0x32>
  for(fd = 0; fd < NOFILE; fd++){
    80004bba:	2505                	addiw	a0,a0,1
    80004bbc:	07a1                	addi	a5,a5,8
    80004bbe:	fed51ce3          	bne	a0,a3,80004bb6 <fdalloc+0x1a>
      p->ofile[fd] = f;
      return fd;
    }
  }
  return -1;
    80004bc2:	557d                	li	a0,-1
}
    80004bc4:	60e2                	ld	ra,24(sp)
    80004bc6:	6442                	ld	s0,16(sp)
    80004bc8:	64a2                	ld	s1,8(sp)
    80004bca:	6105                	addi	sp,sp,32
    80004bcc:	8082                	ret
      p->ofile[fd] = f;
    80004bce:	00351793          	slli	a5,a0,0x3
    80004bd2:	0d078793          	addi	a5,a5,208
    80004bd6:	963e                	add	a2,a2,a5
    80004bd8:	e204                	sd	s1,0(a2)
      return fd;
    80004bda:	b7ed                	j	80004bc4 <fdalloc+0x28>

0000000080004bdc <create>:
  return -1;
}

static struct inode*
create(char *path, short type, short major, short minor)
{
    80004bdc:	715d                	addi	sp,sp,-80
    80004bde:	e486                	sd	ra,72(sp)
    80004be0:	e0a2                	sd	s0,64(sp)
    80004be2:	fc26                	sd	s1,56(sp)
    80004be4:	f84a                	sd	s2,48(sp)
    80004be6:	f44e                	sd	s3,40(sp)
    80004be8:	f052                	sd	s4,32(sp)
    80004bea:	ec56                	sd	s5,24(sp)
    80004bec:	e85a                	sd	s6,16(sp)
    80004bee:	0880                	addi	s0,sp,80
    80004bf0:	892e                	mv	s2,a1
    80004bf2:	8a2e                	mv	s4,a1
    80004bf4:	8ab2                	mv	s5,a2
    80004bf6:	8b36                	mv	s6,a3
  struct inode *ip, *dp;
  char name[DIRSIZ];

  if((dp = nameiparent(path, name)) == 0)
    80004bf8:	fb040593          	addi	a1,s0,-80
    80004bfc:	ff7fe0ef          	jal	80003bf2 <nameiparent>
    80004c00:	84aa                	mv	s1,a0
    80004c02:	10050763          	beqz	a0,80004d10 <create+0x134>
    return 0;

  ilock(dp);
    80004c06:	fa4fe0ef          	jal	800033aa <ilock>

  if((ip = dirlookup(dp, name, 0)) != 0){
    80004c0a:	4601                	li	a2,0
    80004c0c:	fb040593          	addi	a1,s0,-80
    80004c10:	8526                	mv	a0,s1
    80004c12:	d33fe0ef          	jal	80003944 <dirlookup>
    80004c16:	89aa                	mv	s3,a0
    80004c18:	c131                	beqz	a0,80004c5c <create+0x80>
    iunlockput(dp);
    80004c1a:	8526                	mv	a0,s1
    80004c1c:	99bfe0ef          	jal	800035b6 <iunlockput>
    ilock(ip);
    80004c20:	854e                	mv	a0,s3
    80004c22:	f88fe0ef          	jal	800033aa <ilock>
    if(type == T_FILE && (ip->type == T_FILE || ip->type == T_DEVICE))
    80004c26:	4789                	li	a5,2
    80004c28:	02f91563          	bne	s2,a5,80004c52 <create+0x76>
    80004c2c:	0449d783          	lhu	a5,68(s3)
    80004c30:	37f9                	addiw	a5,a5,-2
    80004c32:	17c2                	slli	a5,a5,0x30
    80004c34:	93c1                	srli	a5,a5,0x30
    80004c36:	4705                	li	a4,1
    80004c38:	00f76d63          	bltu	a4,a5,80004c52 <create+0x76>
  ip->nlink = 0;
  iupdate(ip);
  iunlockput(ip);
  iunlockput(dp);
  return 0;
}
    80004c3c:	854e                	mv	a0,s3
    80004c3e:	60a6                	ld	ra,72(sp)
    80004c40:	6406                	ld	s0,64(sp)
    80004c42:	74e2                	ld	s1,56(sp)
    80004c44:	7942                	ld	s2,48(sp)
    80004c46:	79a2                	ld	s3,40(sp)
    80004c48:	7a02                	ld	s4,32(sp)
    80004c4a:	6ae2                	ld	s5,24(sp)
    80004c4c:	6b42                	ld	s6,16(sp)
    80004c4e:	6161                	addi	sp,sp,80
    80004c50:	8082                	ret
    iunlockput(ip);
    80004c52:	854e                	mv	a0,s3
    80004c54:	963fe0ef          	jal	800035b6 <iunlockput>
    return 0;
    80004c58:	4981                	li	s3,0
    80004c5a:	b7cd                	j	80004c3c <create+0x60>
  if((ip = ialloc(dp->dev, type)) == 0){
    80004c5c:	85ca                	mv	a1,s2
    80004c5e:	4088                	lw	a0,0(s1)
    80004c60:	ddafe0ef          	jal	8000323a <ialloc>
    80004c64:	892a                	mv	s2,a0
    80004c66:	cd15                	beqz	a0,80004ca2 <create+0xc6>
  ilock(ip);
    80004c68:	f42fe0ef          	jal	800033aa <ilock>
  ip->major = major;
    80004c6c:	05591323          	sh	s5,70(s2)
  ip->minor = minor;
    80004c70:	05691423          	sh	s6,72(s2)
  ip->nlink = 1;
    80004c74:	4785                	li	a5,1
    80004c76:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80004c7a:	854a                	mv	a0,s2
    80004c7c:	e7afe0ef          	jal	800032f6 <iupdate>
  if(type == T_DIR){  // Create . and .. entries.
    80004c80:	4705                	li	a4,1
    80004c82:	02ea0463          	beq	s4,a4,80004caa <create+0xce>
  if(dirlink(dp, name, ip->inum) < 0)
    80004c86:	00492603          	lw	a2,4(s2)
    80004c8a:	fb040593          	addi	a1,s0,-80
    80004c8e:	8526                	mv	a0,s1
    80004c90:	e9ffe0ef          	jal	80003b2e <dirlink>
    80004c94:	06054263          	bltz	a0,80004cf8 <create+0x11c>
  iunlockput(dp);
    80004c98:	8526                	mv	a0,s1
    80004c9a:	91dfe0ef          	jal	800035b6 <iunlockput>
  return ip;
    80004c9e:	89ca                	mv	s3,s2
    80004ca0:	bf71                	j	80004c3c <create+0x60>
    iunlockput(dp);
    80004ca2:	8526                	mv	a0,s1
    80004ca4:	913fe0ef          	jal	800035b6 <iunlockput>
    return 0;
    80004ca8:	bf51                	j	80004c3c <create+0x60>
    if(dirlink(ip, ".", ip->inum) < 0 || dirlink(ip, "..", dp->inum) < 0)
    80004caa:	00492603          	lw	a2,4(s2)
    80004cae:	00003597          	auipc	a1,0x3
    80004cb2:	8f258593          	addi	a1,a1,-1806 # 800075a0 <etext+0x5a0>
    80004cb6:	854a                	mv	a0,s2
    80004cb8:	e77fe0ef          	jal	80003b2e <dirlink>
    80004cbc:	02054e63          	bltz	a0,80004cf8 <create+0x11c>
    80004cc0:	40d0                	lw	a2,4(s1)
    80004cc2:	00003597          	auipc	a1,0x3
    80004cc6:	8e658593          	addi	a1,a1,-1818 # 800075a8 <etext+0x5a8>
    80004cca:	854a                	mv	a0,s2
    80004ccc:	e63fe0ef          	jal	80003b2e <dirlink>
    80004cd0:	02054463          	bltz	a0,80004cf8 <create+0x11c>
  if(dirlink(dp, name, ip->inum) < 0)
    80004cd4:	00492603          	lw	a2,4(s2)
    80004cd8:	fb040593          	addi	a1,s0,-80
    80004cdc:	8526                	mv	a0,s1
    80004cde:	e51fe0ef          	jal	80003b2e <dirlink>
    80004ce2:	00054b63          	bltz	a0,80004cf8 <create+0x11c>
    dp->nlink++;  // for ".."
    80004ce6:	04a4d783          	lhu	a5,74(s1)
    80004cea:	2785                	addiw	a5,a5,1
    80004cec:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    80004cf0:	8526                	mv	a0,s1
    80004cf2:	e04fe0ef          	jal	800032f6 <iupdate>
    80004cf6:	b74d                	j	80004c98 <create+0xbc>
  ip->nlink = 0;
    80004cf8:	04091523          	sh	zero,74(s2)
  iupdate(ip);
    80004cfc:	854a                	mv	a0,s2
    80004cfe:	df8fe0ef          	jal	800032f6 <iupdate>
  iunlockput(ip);
    80004d02:	854a                	mv	a0,s2
    80004d04:	8b3fe0ef          	jal	800035b6 <iunlockput>
  iunlockput(dp);
    80004d08:	8526                	mv	a0,s1
    80004d0a:	8adfe0ef          	jal	800035b6 <iunlockput>
  return 0;
    80004d0e:	b73d                	j	80004c3c <create+0x60>
    return 0;
    80004d10:	89aa                	mv	s3,a0
    80004d12:	b72d                	j	80004c3c <create+0x60>

0000000080004d14 <sys_dup>:
{
    80004d14:	7179                	addi	sp,sp,-48
    80004d16:	f406                	sd	ra,40(sp)
    80004d18:	f022                	sd	s0,32(sp)
    80004d1a:	1800                	addi	s0,sp,48
  if(argfd(0, 0, &f) < 0)
    80004d1c:	fd840613          	addi	a2,s0,-40
    80004d20:	4581                	li	a1,0
    80004d22:	4501                	li	a0,0
    80004d24:	e1fff0ef          	jal	80004b42 <argfd>
    return -1;
    80004d28:	57fd                	li	a5,-1
  if(argfd(0, 0, &f) < 0)
    80004d2a:	02054363          	bltz	a0,80004d50 <sys_dup+0x3c>
    80004d2e:	ec26                	sd	s1,24(sp)
    80004d30:	e84a                	sd	s2,16(sp)
  if((fd=fdalloc(f)) < 0)
    80004d32:	fd843483          	ld	s1,-40(s0)
    80004d36:	8526                	mv	a0,s1
    80004d38:	e65ff0ef          	jal	80004b9c <fdalloc>
    80004d3c:	892a                	mv	s2,a0
    return -1;
    80004d3e:	57fd                	li	a5,-1
  if((fd=fdalloc(f)) < 0)
    80004d40:	00054d63          	bltz	a0,80004d5a <sys_dup+0x46>
  filedup(f);
    80004d44:	8526                	mv	a0,s1
    80004d46:	c4eff0ef          	jal	80004194 <filedup>
  return fd;
    80004d4a:	87ca                	mv	a5,s2
    80004d4c:	64e2                	ld	s1,24(sp)
    80004d4e:	6942                	ld	s2,16(sp)
}
    80004d50:	853e                	mv	a0,a5
    80004d52:	70a2                	ld	ra,40(sp)
    80004d54:	7402                	ld	s0,32(sp)
    80004d56:	6145                	addi	sp,sp,48
    80004d58:	8082                	ret
    80004d5a:	64e2                	ld	s1,24(sp)
    80004d5c:	6942                	ld	s2,16(sp)
    80004d5e:	bfcd                	j	80004d50 <sys_dup+0x3c>

0000000080004d60 <sys_read>:
{
    80004d60:	7179                	addi	sp,sp,-48
    80004d62:	f406                	sd	ra,40(sp)
    80004d64:	f022                	sd	s0,32(sp)
    80004d66:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004d68:	fd840593          	addi	a1,s0,-40
    80004d6c:	4505                	li	a0,1
    80004d6e:	c8ffd0ef          	jal	800029fc <argaddr>
  argint(2, &n);
    80004d72:	fe440593          	addi	a1,s0,-28
    80004d76:	4509                	li	a0,2
    80004d78:	c69fd0ef          	jal	800029e0 <argint>
  if(argfd(0, 0, &f) < 0)
    80004d7c:	fe840613          	addi	a2,s0,-24
    80004d80:	4581                	li	a1,0
    80004d82:	4501                	li	a0,0
    80004d84:	dbfff0ef          	jal	80004b42 <argfd>
    80004d88:	87aa                	mv	a5,a0
    return -1;
    80004d8a:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004d8c:	0007ca63          	bltz	a5,80004da0 <sys_read+0x40>
  return fileread(f, p, n);
    80004d90:	fe442603          	lw	a2,-28(s0)
    80004d94:	fd843583          	ld	a1,-40(s0)
    80004d98:	fe843503          	ld	a0,-24(s0)
    80004d9c:	d62ff0ef          	jal	800042fe <fileread>
}
    80004da0:	70a2                	ld	ra,40(sp)
    80004da2:	7402                	ld	s0,32(sp)
    80004da4:	6145                	addi	sp,sp,48
    80004da6:	8082                	ret

0000000080004da8 <sys_write>:
{
    80004da8:	7179                	addi	sp,sp,-48
    80004daa:	f406                	sd	ra,40(sp)
    80004dac:	f022                	sd	s0,32(sp)
    80004dae:	1800                	addi	s0,sp,48
  argaddr(1, &p);
    80004db0:	fd840593          	addi	a1,s0,-40
    80004db4:	4505                	li	a0,1
    80004db6:	c47fd0ef          	jal	800029fc <argaddr>
  argint(2, &n);
    80004dba:	fe440593          	addi	a1,s0,-28
    80004dbe:	4509                	li	a0,2
    80004dc0:	c21fd0ef          	jal	800029e0 <argint>
  if(argfd(0, 0, &f) < 0)
    80004dc4:	fe840613          	addi	a2,s0,-24
    80004dc8:	4581                	li	a1,0
    80004dca:	4501                	li	a0,0
    80004dcc:	d77ff0ef          	jal	80004b42 <argfd>
    80004dd0:	87aa                	mv	a5,a0
    return -1;
    80004dd2:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004dd4:	0007ca63          	bltz	a5,80004de8 <sys_write+0x40>
  return filewrite(f, p, n);
    80004dd8:	fe442603          	lw	a2,-28(s0)
    80004ddc:	fd843583          	ld	a1,-40(s0)
    80004de0:	fe843503          	ld	a0,-24(s0)
    80004de4:	ddeff0ef          	jal	800043c2 <filewrite>
}
    80004de8:	70a2                	ld	ra,40(sp)
    80004dea:	7402                	ld	s0,32(sp)
    80004dec:	6145                	addi	sp,sp,48
    80004dee:	8082                	ret

0000000080004df0 <sys_close>:
{
    80004df0:	1101                	addi	sp,sp,-32
    80004df2:	ec06                	sd	ra,24(sp)
    80004df4:	e822                	sd	s0,16(sp)
    80004df6:	1000                	addi	s0,sp,32
  if(argfd(0, &fd, &f) < 0)
    80004df8:	fe040613          	addi	a2,s0,-32
    80004dfc:	fec40593          	addi	a1,s0,-20
    80004e00:	4501                	li	a0,0
    80004e02:	d41ff0ef          	jal	80004b42 <argfd>
    return -1;
    80004e06:	57fd                	li	a5,-1
  if(argfd(0, &fd, &f) < 0)
    80004e08:	02054163          	bltz	a0,80004e2a <sys_close+0x3a>
  myproc()->ofile[fd] = 0;
    80004e0c:	c3bfc0ef          	jal	80001a46 <myproc>
    80004e10:	fec42783          	lw	a5,-20(s0)
    80004e14:	078e                	slli	a5,a5,0x3
    80004e16:	0d078793          	addi	a5,a5,208
    80004e1a:	953e                	add	a0,a0,a5
    80004e1c:	00053023          	sd	zero,0(a0)
  fileclose(f);
    80004e20:	fe043503          	ld	a0,-32(s0)
    80004e24:	bb6ff0ef          	jal	800041da <fileclose>
  return 0;
    80004e28:	4781                	li	a5,0
}
    80004e2a:	853e                	mv	a0,a5
    80004e2c:	60e2                	ld	ra,24(sp)
    80004e2e:	6442                	ld	s0,16(sp)
    80004e30:	6105                	addi	sp,sp,32
    80004e32:	8082                	ret

0000000080004e34 <sys_fstat>:
{
    80004e34:	1101                	addi	sp,sp,-32
    80004e36:	ec06                	sd	ra,24(sp)
    80004e38:	e822                	sd	s0,16(sp)
    80004e3a:	1000                	addi	s0,sp,32
  argaddr(1, &st);
    80004e3c:	fe040593          	addi	a1,s0,-32
    80004e40:	4505                	li	a0,1
    80004e42:	bbbfd0ef          	jal	800029fc <argaddr>
  if(argfd(0, 0, &f) < 0)
    80004e46:	fe840613          	addi	a2,s0,-24
    80004e4a:	4581                	li	a1,0
    80004e4c:	4501                	li	a0,0
    80004e4e:	cf5ff0ef          	jal	80004b42 <argfd>
    80004e52:	87aa                	mv	a5,a0
    return -1;
    80004e54:	557d                	li	a0,-1
  if(argfd(0, 0, &f) < 0)
    80004e56:	0007c863          	bltz	a5,80004e66 <sys_fstat+0x32>
  return filestat(f, st);
    80004e5a:	fe043583          	ld	a1,-32(s0)
    80004e5e:	fe843503          	ld	a0,-24(s0)
    80004e62:	c3aff0ef          	jal	8000429c <filestat>
}
    80004e66:	60e2                	ld	ra,24(sp)
    80004e68:	6442                	ld	s0,16(sp)
    80004e6a:	6105                	addi	sp,sp,32
    80004e6c:	8082                	ret

0000000080004e6e <sys_link>:
{
    80004e6e:	7169                	addi	sp,sp,-304
    80004e70:	f606                	sd	ra,296(sp)
    80004e72:	f222                	sd	s0,288(sp)
    80004e74:	1a00                	addi	s0,sp,304
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e76:	08000613          	li	a2,128
    80004e7a:	ed040593          	addi	a1,s0,-304
    80004e7e:	4501                	li	a0,0
    80004e80:	b99fd0ef          	jal	80002a18 <argstr>
    return -1;
    80004e84:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e86:	0c054e63          	bltz	a0,80004f62 <sys_link+0xf4>
    80004e8a:	08000613          	li	a2,128
    80004e8e:	f5040593          	addi	a1,s0,-176
    80004e92:	4505                	li	a0,1
    80004e94:	b85fd0ef          	jal	80002a18 <argstr>
    return -1;
    80004e98:	57fd                	li	a5,-1
  if(argstr(0, old, MAXPATH) < 0 || argstr(1, new, MAXPATH) < 0)
    80004e9a:	0c054463          	bltz	a0,80004f62 <sys_link+0xf4>
    80004e9e:	ee26                	sd	s1,280(sp)
  begin_op();
    80004ea0:	f17fe0ef          	jal	80003db6 <begin_op>
  if((ip = namei(old)) == 0){
    80004ea4:	ed040513          	addi	a0,s0,-304
    80004ea8:	d31fe0ef          	jal	80003bd8 <namei>
    80004eac:	84aa                	mv	s1,a0
    80004eae:	c53d                	beqz	a0,80004f1c <sys_link+0xae>
  ilock(ip);
    80004eb0:	cfafe0ef          	jal	800033aa <ilock>
  if(ip->type == T_DIR){
    80004eb4:	04449703          	lh	a4,68(s1)
    80004eb8:	4785                	li	a5,1
    80004eba:	06f70663          	beq	a4,a5,80004f26 <sys_link+0xb8>
    80004ebe:	ea4a                	sd	s2,272(sp)
  ip->nlink++;
    80004ec0:	04a4d783          	lhu	a5,74(s1)
    80004ec4:	2785                	addiw	a5,a5,1
    80004ec6:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004eca:	8526                	mv	a0,s1
    80004ecc:	c2afe0ef          	jal	800032f6 <iupdate>
  iunlock(ip);
    80004ed0:	8526                	mv	a0,s1
    80004ed2:	d86fe0ef          	jal	80003458 <iunlock>
  if((dp = nameiparent(new, name)) == 0)
    80004ed6:	fd040593          	addi	a1,s0,-48
    80004eda:	f5040513          	addi	a0,s0,-176
    80004ede:	d15fe0ef          	jal	80003bf2 <nameiparent>
    80004ee2:	892a                	mv	s2,a0
    80004ee4:	cd21                	beqz	a0,80004f3c <sys_link+0xce>
  ilock(dp);
    80004ee6:	cc4fe0ef          	jal	800033aa <ilock>
  if(dp->dev != ip->dev || dirlink(dp, name, ip->inum) < 0){
    80004eea:	854a                	mv	a0,s2
    80004eec:	00092703          	lw	a4,0(s2)
    80004ef0:	409c                	lw	a5,0(s1)
    80004ef2:	04f71263          	bne	a4,a5,80004f36 <sys_link+0xc8>
    80004ef6:	40d0                	lw	a2,4(s1)
    80004ef8:	fd040593          	addi	a1,s0,-48
    80004efc:	c33fe0ef          	jal	80003b2e <dirlink>
    80004f00:	02054b63          	bltz	a0,80004f36 <sys_link+0xc8>
  iunlockput(dp);
    80004f04:	854a                	mv	a0,s2
    80004f06:	eb0fe0ef          	jal	800035b6 <iunlockput>
  iput(ip);
    80004f0a:	8526                	mv	a0,s1
    80004f0c:	e20fe0ef          	jal	8000352c <iput>
  end_op();
    80004f10:	f17fe0ef          	jal	80003e26 <end_op>
  return 0;
    80004f14:	4781                	li	a5,0
    80004f16:	64f2                	ld	s1,280(sp)
    80004f18:	6952                	ld	s2,272(sp)
    80004f1a:	a0a1                	j	80004f62 <sys_link+0xf4>
    end_op();
    80004f1c:	f0bfe0ef          	jal	80003e26 <end_op>
    return -1;
    80004f20:	57fd                	li	a5,-1
    80004f22:	64f2                	ld	s1,280(sp)
    80004f24:	a83d                	j	80004f62 <sys_link+0xf4>
    iunlockput(ip);
    80004f26:	8526                	mv	a0,s1
    80004f28:	e8efe0ef          	jal	800035b6 <iunlockput>
    end_op();
    80004f2c:	efbfe0ef          	jal	80003e26 <end_op>
    return -1;
    80004f30:	57fd                	li	a5,-1
    80004f32:	64f2                	ld	s1,280(sp)
    80004f34:	a03d                	j	80004f62 <sys_link+0xf4>
    iunlockput(dp);
    80004f36:	854a                	mv	a0,s2
    80004f38:	e7efe0ef          	jal	800035b6 <iunlockput>
  ilock(ip);
    80004f3c:	8526                	mv	a0,s1
    80004f3e:	c6cfe0ef          	jal	800033aa <ilock>
  ip->nlink--;
    80004f42:	04a4d783          	lhu	a5,74(s1)
    80004f46:	37fd                	addiw	a5,a5,-1
    80004f48:	04f49523          	sh	a5,74(s1)
  iupdate(ip);
    80004f4c:	8526                	mv	a0,s1
    80004f4e:	ba8fe0ef          	jal	800032f6 <iupdate>
  iunlockput(ip);
    80004f52:	8526                	mv	a0,s1
    80004f54:	e62fe0ef          	jal	800035b6 <iunlockput>
  end_op();
    80004f58:	ecffe0ef          	jal	80003e26 <end_op>
  return -1;
    80004f5c:	57fd                	li	a5,-1
    80004f5e:	64f2                	ld	s1,280(sp)
    80004f60:	6952                	ld	s2,272(sp)
}
    80004f62:	853e                	mv	a0,a5
    80004f64:	70b2                	ld	ra,296(sp)
    80004f66:	7412                	ld	s0,288(sp)
    80004f68:	6155                	addi	sp,sp,304
    80004f6a:	8082                	ret

0000000080004f6c <sys_unlink>:
{
    80004f6c:	7151                	addi	sp,sp,-240
    80004f6e:	f586                	sd	ra,232(sp)
    80004f70:	f1a2                	sd	s0,224(sp)
    80004f72:	1980                	addi	s0,sp,240
  if(argstr(0, path, MAXPATH) < 0)
    80004f74:	08000613          	li	a2,128
    80004f78:	f3040593          	addi	a1,s0,-208
    80004f7c:	4501                	li	a0,0
    80004f7e:	a9bfd0ef          	jal	80002a18 <argstr>
    80004f82:	14054d63          	bltz	a0,800050dc <sys_unlink+0x170>
    80004f86:	eda6                	sd	s1,216(sp)
  begin_op();
    80004f88:	e2ffe0ef          	jal	80003db6 <begin_op>
  if((dp = nameiparent(path, name)) == 0){
    80004f8c:	fb040593          	addi	a1,s0,-80
    80004f90:	f3040513          	addi	a0,s0,-208
    80004f94:	c5ffe0ef          	jal	80003bf2 <nameiparent>
    80004f98:	84aa                	mv	s1,a0
    80004f9a:	c955                	beqz	a0,8000504e <sys_unlink+0xe2>
  ilock(dp);
    80004f9c:	c0efe0ef          	jal	800033aa <ilock>
  if(namecmp(name, ".") == 0 || namecmp(name, "..") == 0)
    80004fa0:	00002597          	auipc	a1,0x2
    80004fa4:	60058593          	addi	a1,a1,1536 # 800075a0 <etext+0x5a0>
    80004fa8:	fb040513          	addi	a0,s0,-80
    80004fac:	983fe0ef          	jal	8000392e <namecmp>
    80004fb0:	10050b63          	beqz	a0,800050c6 <sys_unlink+0x15a>
    80004fb4:	00002597          	auipc	a1,0x2
    80004fb8:	5f458593          	addi	a1,a1,1524 # 800075a8 <etext+0x5a8>
    80004fbc:	fb040513          	addi	a0,s0,-80
    80004fc0:	96ffe0ef          	jal	8000392e <namecmp>
    80004fc4:	10050163          	beqz	a0,800050c6 <sys_unlink+0x15a>
    80004fc8:	e9ca                	sd	s2,208(sp)
  if((ip = dirlookup(dp, name, &off)) == 0)
    80004fca:	f2c40613          	addi	a2,s0,-212
    80004fce:	fb040593          	addi	a1,s0,-80
    80004fd2:	8526                	mv	a0,s1
    80004fd4:	971fe0ef          	jal	80003944 <dirlookup>
    80004fd8:	892a                	mv	s2,a0
    80004fda:	0e050563          	beqz	a0,800050c4 <sys_unlink+0x158>
    80004fde:	e5ce                	sd	s3,200(sp)
  ilock(ip);
    80004fe0:	bcafe0ef          	jal	800033aa <ilock>
  if(ip->nlink < 1)
    80004fe4:	04a91783          	lh	a5,74(s2)
    80004fe8:	06f05863          	blez	a5,80005058 <sys_unlink+0xec>
  if(ip->type == T_DIR && !isdirempty(ip)){
    80004fec:	04491703          	lh	a4,68(s2)
    80004ff0:	4785                	li	a5,1
    80004ff2:	06f70963          	beq	a4,a5,80005064 <sys_unlink+0xf8>
  memset(&de, 0, sizeof(de));
    80004ff6:	fc040993          	addi	s3,s0,-64
    80004ffa:	4641                	li	a2,16
    80004ffc:	4581                	li	a1,0
    80004ffe:	854e                	mv	a0,s3
    80005000:	cf9fb0ef          	jal	80000cf8 <memset>
  if(writei(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005004:	4741                	li	a4,16
    80005006:	f2c42683          	lw	a3,-212(s0)
    8000500a:	864e                	mv	a2,s3
    8000500c:	4581                	li	a1,0
    8000500e:	8526                	mv	a0,s1
    80005010:	81ffe0ef          	jal	8000382e <writei>
    80005014:	47c1                	li	a5,16
    80005016:	08f51863          	bne	a0,a5,800050a6 <sys_unlink+0x13a>
  if(ip->type == T_DIR){
    8000501a:	04491703          	lh	a4,68(s2)
    8000501e:	4785                	li	a5,1
    80005020:	08f70963          	beq	a4,a5,800050b2 <sys_unlink+0x146>
  iunlockput(dp);
    80005024:	8526                	mv	a0,s1
    80005026:	d90fe0ef          	jal	800035b6 <iunlockput>
  ip->nlink--;
    8000502a:	04a95783          	lhu	a5,74(s2)
    8000502e:	37fd                	addiw	a5,a5,-1
    80005030:	04f91523          	sh	a5,74(s2)
  iupdate(ip);
    80005034:	854a                	mv	a0,s2
    80005036:	ac0fe0ef          	jal	800032f6 <iupdate>
  iunlockput(ip);
    8000503a:	854a                	mv	a0,s2
    8000503c:	d7afe0ef          	jal	800035b6 <iunlockput>
  end_op();
    80005040:	de7fe0ef          	jal	80003e26 <end_op>
  return 0;
    80005044:	4501                	li	a0,0
    80005046:	64ee                	ld	s1,216(sp)
    80005048:	694e                	ld	s2,208(sp)
    8000504a:	69ae                	ld	s3,200(sp)
    8000504c:	a061                	j	800050d4 <sys_unlink+0x168>
    end_op();
    8000504e:	dd9fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005052:	557d                	li	a0,-1
    80005054:	64ee                	ld	s1,216(sp)
    80005056:	a8bd                	j	800050d4 <sys_unlink+0x168>
    panic("unlink: nlink < 1");
    80005058:	00002517          	auipc	a0,0x2
    8000505c:	55850513          	addi	a0,a0,1368 # 800075b0 <etext+0x5b0>
    80005060:	fc4fb0ef          	jal	80000824 <panic>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    80005064:	04c92703          	lw	a4,76(s2)
    80005068:	02000793          	li	a5,32
    8000506c:	f8e7f5e3          	bgeu	a5,a4,80004ff6 <sys_unlink+0x8a>
    80005070:	89be                	mv	s3,a5
    if(readi(dp, 0, (uint64)&de, off, sizeof(de)) != sizeof(de))
    80005072:	4741                	li	a4,16
    80005074:	86ce                	mv	a3,s3
    80005076:	f1840613          	addi	a2,s0,-232
    8000507a:	4581                	li	a1,0
    8000507c:	854a                	mv	a0,s2
    8000507e:	ebefe0ef          	jal	8000373c <readi>
    80005082:	47c1                	li	a5,16
    80005084:	00f51b63          	bne	a0,a5,8000509a <sys_unlink+0x12e>
    if(de.inum != 0)
    80005088:	f1845783          	lhu	a5,-232(s0)
    8000508c:	ebb1                	bnez	a5,800050e0 <sys_unlink+0x174>
  for(off=2*sizeof(de); off<dp->size; off+=sizeof(de)){
    8000508e:	29c1                	addiw	s3,s3,16
    80005090:	04c92783          	lw	a5,76(s2)
    80005094:	fcf9efe3          	bltu	s3,a5,80005072 <sys_unlink+0x106>
    80005098:	bfb9                	j	80004ff6 <sys_unlink+0x8a>
      panic("isdirempty: readi");
    8000509a:	00002517          	auipc	a0,0x2
    8000509e:	52e50513          	addi	a0,a0,1326 # 800075c8 <etext+0x5c8>
    800050a2:	f82fb0ef          	jal	80000824 <panic>
    panic("unlink: writei");
    800050a6:	00002517          	auipc	a0,0x2
    800050aa:	53a50513          	addi	a0,a0,1338 # 800075e0 <etext+0x5e0>
    800050ae:	f76fb0ef          	jal	80000824 <panic>
    dp->nlink--;
    800050b2:	04a4d783          	lhu	a5,74(s1)
    800050b6:	37fd                	addiw	a5,a5,-1
    800050b8:	04f49523          	sh	a5,74(s1)
    iupdate(dp);
    800050bc:	8526                	mv	a0,s1
    800050be:	a38fe0ef          	jal	800032f6 <iupdate>
    800050c2:	b78d                	j	80005024 <sys_unlink+0xb8>
    800050c4:	694e                	ld	s2,208(sp)
  iunlockput(dp);
    800050c6:	8526                	mv	a0,s1
    800050c8:	ceefe0ef          	jal	800035b6 <iunlockput>
  end_op();
    800050cc:	d5bfe0ef          	jal	80003e26 <end_op>
  return -1;
    800050d0:	557d                	li	a0,-1
    800050d2:	64ee                	ld	s1,216(sp)
}
    800050d4:	70ae                	ld	ra,232(sp)
    800050d6:	740e                	ld	s0,224(sp)
    800050d8:	616d                	addi	sp,sp,240
    800050da:	8082                	ret
    return -1;
    800050dc:	557d                	li	a0,-1
    800050de:	bfdd                	j	800050d4 <sys_unlink+0x168>
    iunlockput(ip);
    800050e0:	854a                	mv	a0,s2
    800050e2:	cd4fe0ef          	jal	800035b6 <iunlockput>
    goto bad;
    800050e6:	694e                	ld	s2,208(sp)
    800050e8:	69ae                	ld	s3,200(sp)
    800050ea:	bff1                	j	800050c6 <sys_unlink+0x15a>

00000000800050ec <sys_open>:

uint64
sys_open(void)
{
    800050ec:	7131                	addi	sp,sp,-192
    800050ee:	fd06                	sd	ra,184(sp)
    800050f0:	f922                	sd	s0,176(sp)
    800050f2:	0180                	addi	s0,sp,192
  int fd, omode;
  struct file *f;
  struct inode *ip;
  int n;

  argint(1, &omode);
    800050f4:	f4c40593          	addi	a1,s0,-180
    800050f8:	4505                	li	a0,1
    800050fa:	8e7fd0ef          	jal	800029e0 <argint>
  if((n = argstr(0, path, MAXPATH)) < 0)
    800050fe:	08000613          	li	a2,128
    80005102:	f5040593          	addi	a1,s0,-176
    80005106:	4501                	li	a0,0
    80005108:	911fd0ef          	jal	80002a18 <argstr>
    8000510c:	87aa                	mv	a5,a0
    return -1;
    8000510e:	557d                	li	a0,-1
  if((n = argstr(0, path, MAXPATH)) < 0)
    80005110:	0a07c363          	bltz	a5,800051b6 <sys_open+0xca>
    80005114:	f526                	sd	s1,168(sp)

  begin_op();
    80005116:	ca1fe0ef          	jal	80003db6 <begin_op>

  if(omode & O_CREATE){
    8000511a:	f4c42783          	lw	a5,-180(s0)
    8000511e:	2007f793          	andi	a5,a5,512
    80005122:	c3dd                	beqz	a5,800051c8 <sys_open+0xdc>
    ip = create(path, T_FILE, 0, 0);
    80005124:	4681                	li	a3,0
    80005126:	4601                	li	a2,0
    80005128:	4589                	li	a1,2
    8000512a:	f5040513          	addi	a0,s0,-176
    8000512e:	aafff0ef          	jal	80004bdc <create>
    80005132:	84aa                	mv	s1,a0
    if(ip == 0){
    80005134:	c549                	beqz	a0,800051be <sys_open+0xd2>
      end_op();
      return -1;
    }
  }

  if(ip->type == T_DEVICE && (ip->major < 0 || ip->major >= NDEV)){
    80005136:	04449703          	lh	a4,68(s1)
    8000513a:	478d                	li	a5,3
    8000513c:	00f71763          	bne	a4,a5,8000514a <sys_open+0x5e>
    80005140:	0464d703          	lhu	a4,70(s1)
    80005144:	47a5                	li	a5,9
    80005146:	0ae7ee63          	bltu	a5,a4,80005202 <sys_open+0x116>
    8000514a:	f14a                	sd	s2,160(sp)
    iunlockput(ip);
    end_op();
    return -1;
  }

  if((f = filealloc()) == 0 || (fd = fdalloc(f)) < 0){
    8000514c:	febfe0ef          	jal	80004136 <filealloc>
    80005150:	892a                	mv	s2,a0
    80005152:	c561                	beqz	a0,8000521a <sys_open+0x12e>
    80005154:	ed4e                	sd	s3,152(sp)
    80005156:	a47ff0ef          	jal	80004b9c <fdalloc>
    8000515a:	89aa                	mv	s3,a0
    8000515c:	0a054b63          	bltz	a0,80005212 <sys_open+0x126>
    iunlockput(ip);
    end_op();
    return -1;
  }

  if(ip->type == T_DEVICE){
    80005160:	04449703          	lh	a4,68(s1)
    80005164:	478d                	li	a5,3
    80005166:	0cf70363          	beq	a4,a5,8000522c <sys_open+0x140>
    f->type = FD_DEVICE;
    f->major = ip->major;
  } else {
    f->type = FD_INODE;
    8000516a:	4789                	li	a5,2
    8000516c:	00f92023          	sw	a5,0(s2)
    f->off = 0;
    80005170:	02092023          	sw	zero,32(s2)
  }
  f->ip = ip;
    80005174:	00993c23          	sd	s1,24(s2)
  f->readable = !(omode & O_WRONLY);
    80005178:	f4c42783          	lw	a5,-180(s0)
    8000517c:	0017f713          	andi	a4,a5,1
    80005180:	00174713          	xori	a4,a4,1
    80005184:	00e90423          	sb	a4,8(s2)
  f->writable = (omode & O_WRONLY) || (omode & O_RDWR);
    80005188:	0037f713          	andi	a4,a5,3
    8000518c:	00e03733          	snez	a4,a4
    80005190:	00e904a3          	sb	a4,9(s2)

  if((omode & O_TRUNC) && ip->type == T_FILE){
    80005194:	4007f793          	andi	a5,a5,1024
    80005198:	c791                	beqz	a5,800051a4 <sys_open+0xb8>
    8000519a:	04449703          	lh	a4,68(s1)
    8000519e:	4789                	li	a5,2
    800051a0:	08f70d63          	beq	a4,a5,8000523a <sys_open+0x14e>
    itrunc(ip);
  }

  iunlock(ip);
    800051a4:	8526                	mv	a0,s1
    800051a6:	ab2fe0ef          	jal	80003458 <iunlock>
  end_op();
    800051aa:	c7dfe0ef          	jal	80003e26 <end_op>

  return fd;
    800051ae:	854e                	mv	a0,s3
    800051b0:	74aa                	ld	s1,168(sp)
    800051b2:	790a                	ld	s2,160(sp)
    800051b4:	69ea                	ld	s3,152(sp)
}
    800051b6:	70ea                	ld	ra,184(sp)
    800051b8:	744a                	ld	s0,176(sp)
    800051ba:	6129                	addi	sp,sp,192
    800051bc:	8082                	ret
      end_op();
    800051be:	c69fe0ef          	jal	80003e26 <end_op>
      return -1;
    800051c2:	557d                	li	a0,-1
    800051c4:	74aa                	ld	s1,168(sp)
    800051c6:	bfc5                	j	800051b6 <sys_open+0xca>
    if((ip = namei(path)) == 0){
    800051c8:	f5040513          	addi	a0,s0,-176
    800051cc:	a0dfe0ef          	jal	80003bd8 <namei>
    800051d0:	84aa                	mv	s1,a0
    800051d2:	c11d                	beqz	a0,800051f8 <sys_open+0x10c>
    ilock(ip);
    800051d4:	9d6fe0ef          	jal	800033aa <ilock>
    if(ip->type == T_DIR && omode != O_RDONLY){
    800051d8:	04449703          	lh	a4,68(s1)
    800051dc:	4785                	li	a5,1
    800051de:	f4f71ce3          	bne	a4,a5,80005136 <sys_open+0x4a>
    800051e2:	f4c42783          	lw	a5,-180(s0)
    800051e6:	d3b5                	beqz	a5,8000514a <sys_open+0x5e>
      iunlockput(ip);
    800051e8:	8526                	mv	a0,s1
    800051ea:	bccfe0ef          	jal	800035b6 <iunlockput>
      end_op();
    800051ee:	c39fe0ef          	jal	80003e26 <end_op>
      return -1;
    800051f2:	557d                	li	a0,-1
    800051f4:	74aa                	ld	s1,168(sp)
    800051f6:	b7c1                	j	800051b6 <sys_open+0xca>
      end_op();
    800051f8:	c2ffe0ef          	jal	80003e26 <end_op>
      return -1;
    800051fc:	557d                	li	a0,-1
    800051fe:	74aa                	ld	s1,168(sp)
    80005200:	bf5d                	j	800051b6 <sys_open+0xca>
    iunlockput(ip);
    80005202:	8526                	mv	a0,s1
    80005204:	bb2fe0ef          	jal	800035b6 <iunlockput>
    end_op();
    80005208:	c1ffe0ef          	jal	80003e26 <end_op>
    return -1;
    8000520c:	557d                	li	a0,-1
    8000520e:	74aa                	ld	s1,168(sp)
    80005210:	b75d                	j	800051b6 <sys_open+0xca>
      fileclose(f);
    80005212:	854a                	mv	a0,s2
    80005214:	fc7fe0ef          	jal	800041da <fileclose>
    80005218:	69ea                	ld	s3,152(sp)
    iunlockput(ip);
    8000521a:	8526                	mv	a0,s1
    8000521c:	b9afe0ef          	jal	800035b6 <iunlockput>
    end_op();
    80005220:	c07fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005224:	557d                	li	a0,-1
    80005226:	74aa                	ld	s1,168(sp)
    80005228:	790a                	ld	s2,160(sp)
    8000522a:	b771                	j	800051b6 <sys_open+0xca>
    f->type = FD_DEVICE;
    8000522c:	00e92023          	sw	a4,0(s2)
    f->major = ip->major;
    80005230:	04649783          	lh	a5,70(s1)
    80005234:	02f91223          	sh	a5,36(s2)
    80005238:	bf35                	j	80005174 <sys_open+0x88>
    itrunc(ip);
    8000523a:	8526                	mv	a0,s1
    8000523c:	a5cfe0ef          	jal	80003498 <itrunc>
    80005240:	b795                	j	800051a4 <sys_open+0xb8>

0000000080005242 <sys_mkdir>:

uint64
sys_mkdir(void)
{
    80005242:	7175                	addi	sp,sp,-144
    80005244:	e506                	sd	ra,136(sp)
    80005246:	e122                	sd	s0,128(sp)
    80005248:	0900                	addi	s0,sp,144
  char path[MAXPATH];
  struct inode *ip;

  begin_op();
    8000524a:	b6dfe0ef          	jal	80003db6 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = create(path, T_DIR, 0, 0)) == 0){
    8000524e:	08000613          	li	a2,128
    80005252:	f7040593          	addi	a1,s0,-144
    80005256:	4501                	li	a0,0
    80005258:	fc0fd0ef          	jal	80002a18 <argstr>
    8000525c:	02054363          	bltz	a0,80005282 <sys_mkdir+0x40>
    80005260:	4681                	li	a3,0
    80005262:	4601                	li	a2,0
    80005264:	4585                	li	a1,1
    80005266:	f7040513          	addi	a0,s0,-144
    8000526a:	973ff0ef          	jal	80004bdc <create>
    8000526e:	c911                	beqz	a0,80005282 <sys_mkdir+0x40>
    end_op();
    return -1;
  }
  iunlockput(ip);
    80005270:	b46fe0ef          	jal	800035b6 <iunlockput>
  end_op();
    80005274:	bb3fe0ef          	jal	80003e26 <end_op>
  return 0;
    80005278:	4501                	li	a0,0
}
    8000527a:	60aa                	ld	ra,136(sp)
    8000527c:	640a                	ld	s0,128(sp)
    8000527e:	6149                	addi	sp,sp,144
    80005280:	8082                	ret
    end_op();
    80005282:	ba5fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005286:	557d                	li	a0,-1
    80005288:	bfcd                	j	8000527a <sys_mkdir+0x38>

000000008000528a <sys_mknod>:

uint64
sys_mknod(void)
{
    8000528a:	7135                	addi	sp,sp,-160
    8000528c:	ed06                	sd	ra,152(sp)
    8000528e:	e922                	sd	s0,144(sp)
    80005290:	1100                	addi	s0,sp,160
  struct inode *ip;
  char path[MAXPATH];
  int major, minor;

  begin_op();
    80005292:	b25fe0ef          	jal	80003db6 <begin_op>
  argint(1, &major);
    80005296:	f6c40593          	addi	a1,s0,-148
    8000529a:	4505                	li	a0,1
    8000529c:	f44fd0ef          	jal	800029e0 <argint>
  argint(2, &minor);
    800052a0:	f6840593          	addi	a1,s0,-152
    800052a4:	4509                	li	a0,2
    800052a6:	f3afd0ef          	jal	800029e0 <argint>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800052aa:	08000613          	li	a2,128
    800052ae:	f7040593          	addi	a1,s0,-144
    800052b2:	4501                	li	a0,0
    800052b4:	f64fd0ef          	jal	80002a18 <argstr>
    800052b8:	02054563          	bltz	a0,800052e2 <sys_mknod+0x58>
     (ip = create(path, T_DEVICE, major, minor)) == 0){
    800052bc:	f6841683          	lh	a3,-152(s0)
    800052c0:	f6c41603          	lh	a2,-148(s0)
    800052c4:	458d                	li	a1,3
    800052c6:	f7040513          	addi	a0,s0,-144
    800052ca:	913ff0ef          	jal	80004bdc <create>
  if((argstr(0, path, MAXPATH)) < 0 ||
    800052ce:	c911                	beqz	a0,800052e2 <sys_mknod+0x58>
    end_op();
    return -1;
  }
  iunlockput(ip);
    800052d0:	ae6fe0ef          	jal	800035b6 <iunlockput>
  end_op();
    800052d4:	b53fe0ef          	jal	80003e26 <end_op>
  return 0;
    800052d8:	4501                	li	a0,0
}
    800052da:	60ea                	ld	ra,152(sp)
    800052dc:	644a                	ld	s0,144(sp)
    800052de:	610d                	addi	sp,sp,160
    800052e0:	8082                	ret
    end_op();
    800052e2:	b45fe0ef          	jal	80003e26 <end_op>
    return -1;
    800052e6:	557d                	li	a0,-1
    800052e8:	bfcd                	j	800052da <sys_mknod+0x50>

00000000800052ea <sys_chdir>:

uint64
sys_chdir(void)
{
    800052ea:	7135                	addi	sp,sp,-160
    800052ec:	ed06                	sd	ra,152(sp)
    800052ee:	e922                	sd	s0,144(sp)
    800052f0:	e14a                	sd	s2,128(sp)
    800052f2:	1100                	addi	s0,sp,160
  char path[MAXPATH];
  struct inode *ip;
  struct proc *p = myproc();
    800052f4:	f52fc0ef          	jal	80001a46 <myproc>
    800052f8:	892a                	mv	s2,a0
  
  begin_op();
    800052fa:	abdfe0ef          	jal	80003db6 <begin_op>
  if(argstr(0, path, MAXPATH) < 0 || (ip = namei(path)) == 0){
    800052fe:	08000613          	li	a2,128
    80005302:	f6040593          	addi	a1,s0,-160
    80005306:	4501                	li	a0,0
    80005308:	f10fd0ef          	jal	80002a18 <argstr>
    8000530c:	04054363          	bltz	a0,80005352 <sys_chdir+0x68>
    80005310:	e526                	sd	s1,136(sp)
    80005312:	f6040513          	addi	a0,s0,-160
    80005316:	8c3fe0ef          	jal	80003bd8 <namei>
    8000531a:	84aa                	mv	s1,a0
    8000531c:	c915                	beqz	a0,80005350 <sys_chdir+0x66>
    end_op();
    return -1;
  }
  ilock(ip);
    8000531e:	88cfe0ef          	jal	800033aa <ilock>
  if(ip->type != T_DIR){
    80005322:	04449703          	lh	a4,68(s1)
    80005326:	4785                	li	a5,1
    80005328:	02f71963          	bne	a4,a5,8000535a <sys_chdir+0x70>
    iunlockput(ip);
    end_op();
    return -1;
  }
  iunlock(ip);
    8000532c:	8526                	mv	a0,s1
    8000532e:	92afe0ef          	jal	80003458 <iunlock>
  iput(p->cwd);
    80005332:	15093503          	ld	a0,336(s2)
    80005336:	9f6fe0ef          	jal	8000352c <iput>
  end_op();
    8000533a:	aedfe0ef          	jal	80003e26 <end_op>
  p->cwd = ip;
    8000533e:	14993823          	sd	s1,336(s2)
  return 0;
    80005342:	4501                	li	a0,0
    80005344:	64aa                	ld	s1,136(sp)
}
    80005346:	60ea                	ld	ra,152(sp)
    80005348:	644a                	ld	s0,144(sp)
    8000534a:	690a                	ld	s2,128(sp)
    8000534c:	610d                	addi	sp,sp,160
    8000534e:	8082                	ret
    80005350:	64aa                	ld	s1,136(sp)
    end_op();
    80005352:	ad5fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005356:	557d                	li	a0,-1
    80005358:	b7fd                	j	80005346 <sys_chdir+0x5c>
    iunlockput(ip);
    8000535a:	8526                	mv	a0,s1
    8000535c:	a5afe0ef          	jal	800035b6 <iunlockput>
    end_op();
    80005360:	ac7fe0ef          	jal	80003e26 <end_op>
    return -1;
    80005364:	557d                	li	a0,-1
    80005366:	64aa                	ld	s1,136(sp)
    80005368:	bff9                	j	80005346 <sys_chdir+0x5c>

000000008000536a <sys_exec>:

uint64
sys_exec(void)
{
    8000536a:	7105                	addi	sp,sp,-480
    8000536c:	ef86                	sd	ra,472(sp)
    8000536e:	eba2                	sd	s0,464(sp)
    80005370:	1380                	addi	s0,sp,480
  char path[MAXPATH], *argv[MAXARG];
  int i;
  uint64 uargv, uarg;

  argaddr(1, &uargv);
    80005372:	e2840593          	addi	a1,s0,-472
    80005376:	4505                	li	a0,1
    80005378:	e84fd0ef          	jal	800029fc <argaddr>
  if(argstr(0, path, MAXPATH) < 0) {
    8000537c:	08000613          	li	a2,128
    80005380:	f3040593          	addi	a1,s0,-208
    80005384:	4501                	li	a0,0
    80005386:	e92fd0ef          	jal	80002a18 <argstr>
    8000538a:	87aa                	mv	a5,a0
    return -1;
    8000538c:	557d                	li	a0,-1
  if(argstr(0, path, MAXPATH) < 0) {
    8000538e:	0e07c063          	bltz	a5,8000546e <sys_exec+0x104>
    80005392:	e7a6                	sd	s1,456(sp)
    80005394:	e3ca                	sd	s2,448(sp)
    80005396:	ff4e                	sd	s3,440(sp)
    80005398:	fb52                	sd	s4,432(sp)
    8000539a:	f756                	sd	s5,424(sp)
    8000539c:	f35a                	sd	s6,416(sp)
    8000539e:	ef5e                	sd	s7,408(sp)
  }
  memset(argv, 0, sizeof(argv));
    800053a0:	e3040a13          	addi	s4,s0,-464
    800053a4:	10000613          	li	a2,256
    800053a8:	4581                	li	a1,0
    800053aa:	8552                	mv	a0,s4
    800053ac:	94dfb0ef          	jal	80000cf8 <memset>
  for(i=0;; i++){
    if(i >= NELEM(argv)){
    800053b0:	84d2                	mv	s1,s4
  memset(argv, 0, sizeof(argv));
    800053b2:	89d2                	mv	s3,s4
    800053b4:	4901                	li	s2,0
      goto bad;
    }
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800053b6:	e2040a93          	addi	s5,s0,-480
      break;
    }
    argv[i] = kalloc();
    if(argv[i] == 0)
      goto bad;
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800053ba:	6b05                	lui	s6,0x1
    if(i >= NELEM(argv)){
    800053bc:	02000b93          	li	s7,32
    if(fetchaddr(uargv+sizeof(uint64)*i, (uint64*)&uarg) < 0){
    800053c0:	00391513          	slli	a0,s2,0x3
    800053c4:	85d6                	mv	a1,s5
    800053c6:	e2843783          	ld	a5,-472(s0)
    800053ca:	953e                	add	a0,a0,a5
    800053cc:	d8afd0ef          	jal	80002956 <fetchaddr>
    800053d0:	02054663          	bltz	a0,800053fc <sys_exec+0x92>
    if(uarg == 0){
    800053d4:	e2043783          	ld	a5,-480(s0)
    800053d8:	c7a1                	beqz	a5,80005420 <sys_exec+0xb6>
    argv[i] = kalloc();
    800053da:	f6afb0ef          	jal	80000b44 <kalloc>
    800053de:	85aa                	mv	a1,a0
    800053e0:	00a9b023          	sd	a0,0(s3)
    if(argv[i] == 0)
    800053e4:	cd01                	beqz	a0,800053fc <sys_exec+0x92>
    if(fetchstr(uarg, argv[i], PGSIZE) < 0)
    800053e6:	865a                	mv	a2,s6
    800053e8:	e2043503          	ld	a0,-480(s0)
    800053ec:	db4fd0ef          	jal	800029a0 <fetchstr>
    800053f0:	00054663          	bltz	a0,800053fc <sys_exec+0x92>
    if(i >= NELEM(argv)){
    800053f4:	0905                	addi	s2,s2,1
    800053f6:	09a1                	addi	s3,s3,8
    800053f8:	fd7914e3          	bne	s2,s7,800053c0 <sys_exec+0x56>
    kfree(argv[i]);

  return ret;

 bad:
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    800053fc:	100a0a13          	addi	s4,s4,256
    80005400:	6088                	ld	a0,0(s1)
    80005402:	cd31                	beqz	a0,8000545e <sys_exec+0xf4>
    kfree(argv[i]);
    80005404:	e58fb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005408:	04a1                	addi	s1,s1,8
    8000540a:	ff449be3          	bne	s1,s4,80005400 <sys_exec+0x96>
  return -1;
    8000540e:	557d                	li	a0,-1
    80005410:	64be                	ld	s1,456(sp)
    80005412:	691e                	ld	s2,448(sp)
    80005414:	79fa                	ld	s3,440(sp)
    80005416:	7a5a                	ld	s4,432(sp)
    80005418:	7aba                	ld	s5,424(sp)
    8000541a:	7b1a                	ld	s6,416(sp)
    8000541c:	6bfa                	ld	s7,408(sp)
    8000541e:	a881                	j	8000546e <sys_exec+0x104>
      argv[i] = 0;
    80005420:	0009079b          	sext.w	a5,s2
    80005424:	e3040593          	addi	a1,s0,-464
    80005428:	078e                	slli	a5,a5,0x3
    8000542a:	97ae                	add	a5,a5,a1
    8000542c:	0007b023          	sd	zero,0(a5)
  int ret = kexec(path, argv);
    80005430:	f3040513          	addi	a0,s0,-208
    80005434:	bf2ff0ef          	jal	80004826 <kexec>
    80005438:	892a                	mv	s2,a0
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    8000543a:	100a0a13          	addi	s4,s4,256
    8000543e:	6088                	ld	a0,0(s1)
    80005440:	c511                	beqz	a0,8000544c <sys_exec+0xe2>
    kfree(argv[i]);
    80005442:	e1afb0ef          	jal	80000a5c <kfree>
  for(i = 0; i < NELEM(argv) && argv[i] != 0; i++)
    80005446:	04a1                	addi	s1,s1,8
    80005448:	ff449be3          	bne	s1,s4,8000543e <sys_exec+0xd4>
  return ret;
    8000544c:	854a                	mv	a0,s2
    8000544e:	64be                	ld	s1,456(sp)
    80005450:	691e                	ld	s2,448(sp)
    80005452:	79fa                	ld	s3,440(sp)
    80005454:	7a5a                	ld	s4,432(sp)
    80005456:	7aba                	ld	s5,424(sp)
    80005458:	7b1a                	ld	s6,416(sp)
    8000545a:	6bfa                	ld	s7,408(sp)
    8000545c:	a809                	j	8000546e <sys_exec+0x104>
  return -1;
    8000545e:	557d                	li	a0,-1
    80005460:	64be                	ld	s1,456(sp)
    80005462:	691e                	ld	s2,448(sp)
    80005464:	79fa                	ld	s3,440(sp)
    80005466:	7a5a                	ld	s4,432(sp)
    80005468:	7aba                	ld	s5,424(sp)
    8000546a:	7b1a                	ld	s6,416(sp)
    8000546c:	6bfa                	ld	s7,408(sp)
}
    8000546e:	60fe                	ld	ra,472(sp)
    80005470:	645e                	ld	s0,464(sp)
    80005472:	613d                	addi	sp,sp,480
    80005474:	8082                	ret

0000000080005476 <sys_pipe>:

uint64
sys_pipe(void)
{
    80005476:	7139                	addi	sp,sp,-64
    80005478:	fc06                	sd	ra,56(sp)
    8000547a:	f822                	sd	s0,48(sp)
    8000547c:	f426                	sd	s1,40(sp)
    8000547e:	0080                	addi	s0,sp,64
  uint64 fdarray; // user pointer to array of two integers
  struct file *rf, *wf;
  int fd0, fd1;
  struct proc *p = myproc();
    80005480:	dc6fc0ef          	jal	80001a46 <myproc>
    80005484:	84aa                	mv	s1,a0

  argaddr(0, &fdarray);
    80005486:	fd840593          	addi	a1,s0,-40
    8000548a:	4501                	li	a0,0
    8000548c:	d70fd0ef          	jal	800029fc <argaddr>
  if(pipealloc(&rf, &wf) < 0)
    80005490:	fc840593          	addi	a1,s0,-56
    80005494:	fd040513          	addi	a0,s0,-48
    80005498:	85eff0ef          	jal	800044f6 <pipealloc>
    return -1;
    8000549c:	57fd                	li	a5,-1
  if(pipealloc(&rf, &wf) < 0)
    8000549e:	0a054763          	bltz	a0,8000554c <sys_pipe+0xd6>
  fd0 = -1;
    800054a2:	fcf42223          	sw	a5,-60(s0)
  if((fd0 = fdalloc(rf)) < 0 || (fd1 = fdalloc(wf)) < 0){
    800054a6:	fd043503          	ld	a0,-48(s0)
    800054aa:	ef2ff0ef          	jal	80004b9c <fdalloc>
    800054ae:	fca42223          	sw	a0,-60(s0)
    800054b2:	08054463          	bltz	a0,8000553a <sys_pipe+0xc4>
    800054b6:	fc843503          	ld	a0,-56(s0)
    800054ba:	ee2ff0ef          	jal	80004b9c <fdalloc>
    800054be:	fca42023          	sw	a0,-64(s0)
    800054c2:	06054263          	bltz	a0,80005526 <sys_pipe+0xb0>
      p->ofile[fd0] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800054c6:	4691                	li	a3,4
    800054c8:	fc440613          	addi	a2,s0,-60
    800054cc:	fd843583          	ld	a1,-40(s0)
    800054d0:	68a8                	ld	a0,80(s1)
    800054d2:	adefc0ef          	jal	800017b0 <copyout>
    800054d6:	00054e63          	bltz	a0,800054f2 <sys_pipe+0x7c>
     copyout(p->pagetable, fdarray+sizeof(fd0), (char *)&fd1, sizeof(fd1)) < 0){
    800054da:	4691                	li	a3,4
    800054dc:	fc040613          	addi	a2,s0,-64
    800054e0:	fd843583          	ld	a1,-40(s0)
    800054e4:	95b6                	add	a1,a1,a3
    800054e6:	68a8                	ld	a0,80(s1)
    800054e8:	ac8fc0ef          	jal	800017b0 <copyout>
    p->ofile[fd1] = 0;
    fileclose(rf);
    fileclose(wf);
    return -1;
  }
  return 0;
    800054ec:	4781                	li	a5,0
  if(copyout(p->pagetable, fdarray, (char*)&fd0, sizeof(fd0)) < 0 ||
    800054ee:	04055f63          	bgez	a0,8000554c <sys_pipe+0xd6>
    p->ofile[fd0] = 0;
    800054f2:	fc442783          	lw	a5,-60(s0)
    800054f6:	078e                	slli	a5,a5,0x3
    800054f8:	0d078793          	addi	a5,a5,208
    800054fc:	97a6                	add	a5,a5,s1
    800054fe:	0007b023          	sd	zero,0(a5)
    p->ofile[fd1] = 0;
    80005502:	fc042783          	lw	a5,-64(s0)
    80005506:	078e                	slli	a5,a5,0x3
    80005508:	0d078793          	addi	a5,a5,208
    8000550c:	97a6                	add	a5,a5,s1
    8000550e:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    80005512:	fd043503          	ld	a0,-48(s0)
    80005516:	cc5fe0ef          	jal	800041da <fileclose>
    fileclose(wf);
    8000551a:	fc843503          	ld	a0,-56(s0)
    8000551e:	cbdfe0ef          	jal	800041da <fileclose>
    return -1;
    80005522:	57fd                	li	a5,-1
    80005524:	a025                	j	8000554c <sys_pipe+0xd6>
    if(fd0 >= 0)
    80005526:	fc442783          	lw	a5,-60(s0)
    8000552a:	0007c863          	bltz	a5,8000553a <sys_pipe+0xc4>
      p->ofile[fd0] = 0;
    8000552e:	078e                	slli	a5,a5,0x3
    80005530:	0d078793          	addi	a5,a5,208
    80005534:	97a6                	add	a5,a5,s1
    80005536:	0007b023          	sd	zero,0(a5)
    fileclose(rf);
    8000553a:	fd043503          	ld	a0,-48(s0)
    8000553e:	c9dfe0ef          	jal	800041da <fileclose>
    fileclose(wf);
    80005542:	fc843503          	ld	a0,-56(s0)
    80005546:	c95fe0ef          	jal	800041da <fileclose>
    return -1;
    8000554a:	57fd                	li	a5,-1
}
    8000554c:	853e                	mv	a0,a5
    8000554e:	70e2                	ld	ra,56(sp)
    80005550:	7442                	ld	s0,48(sp)
    80005552:	74a2                	ld	s1,40(sp)
    80005554:	6121                	addi	sp,sp,64
    80005556:	8082                	ret
	...

0000000080005560 <kernelvec>:
.globl kerneltrap
.globl kernelvec
.align 4
kernelvec:
        # make room to save registers.
        addi sp, sp, -256
    80005560:	7111                	addi	sp,sp,-256

        # save caller-saved registers.
        sd ra, 0(sp)
    80005562:	e006                	sd	ra,0(sp)
        # sd sp, 8(sp)
        sd gp, 16(sp)
    80005564:	e80e                	sd	gp,16(sp)
        sd tp, 24(sp)
    80005566:	ec12                	sd	tp,24(sp)
        sd t0, 32(sp)
    80005568:	f016                	sd	t0,32(sp)
        sd t1, 40(sp)
    8000556a:	f41a                	sd	t1,40(sp)
        sd t2, 48(sp)
    8000556c:	f81e                	sd	t2,48(sp)
        sd a0, 72(sp)
    8000556e:	e4aa                	sd	a0,72(sp)
        sd a1, 80(sp)
    80005570:	e8ae                	sd	a1,80(sp)
        sd a2, 88(sp)
    80005572:	ecb2                	sd	a2,88(sp)
        sd a3, 96(sp)
    80005574:	f0b6                	sd	a3,96(sp)
        sd a4, 104(sp)
    80005576:	f4ba                	sd	a4,104(sp)
        sd a5, 112(sp)
    80005578:	f8be                	sd	a5,112(sp)
        sd a6, 120(sp)
    8000557a:	fcc2                	sd	a6,120(sp)
        sd a7, 128(sp)
    8000557c:	e146                	sd	a7,128(sp)
        sd t3, 216(sp)
    8000557e:	edf2                	sd	t3,216(sp)
        sd t4, 224(sp)
    80005580:	f1f6                	sd	t4,224(sp)
        sd t5, 232(sp)
    80005582:	f5fa                	sd	t5,232(sp)
        sd t6, 240(sp)
    80005584:	f9fe                	sd	t6,240(sp)

        # call the C trap handler in trap.c
        call kerneltrap
    80005586:	adefd0ef          	jal	80002864 <kerneltrap>

        # restore registers.
        ld ra, 0(sp)
    8000558a:	6082                	ld	ra,0(sp)
        # ld sp, 8(sp)
        ld gp, 16(sp)
    8000558c:	61c2                	ld	gp,16(sp)
        # not tp (contains hartid), in case we moved CPUs
        ld t0, 32(sp)
    8000558e:	7282                	ld	t0,32(sp)
        ld t1, 40(sp)
    80005590:	7322                	ld	t1,40(sp)
        ld t2, 48(sp)
    80005592:	73c2                	ld	t2,48(sp)
        ld a0, 72(sp)
    80005594:	6526                	ld	a0,72(sp)
        ld a1, 80(sp)
    80005596:	65c6                	ld	a1,80(sp)
        ld a2, 88(sp)
    80005598:	6666                	ld	a2,88(sp)
        ld a3, 96(sp)
    8000559a:	7686                	ld	a3,96(sp)
        ld a4, 104(sp)
    8000559c:	7726                	ld	a4,104(sp)
        ld a5, 112(sp)
    8000559e:	77c6                	ld	a5,112(sp)
        ld a6, 120(sp)
    800055a0:	7866                	ld	a6,120(sp)
        ld a7, 128(sp)
    800055a2:	688a                	ld	a7,128(sp)
        ld t3, 216(sp)
    800055a4:	6e6e                	ld	t3,216(sp)
        ld t4, 224(sp)
    800055a6:	7e8e                	ld	t4,224(sp)
        ld t5, 232(sp)
    800055a8:	7f2e                	ld	t5,232(sp)
        ld t6, 240(sp)
    800055aa:	7fce                	ld	t6,240(sp)

        addi sp, sp, 256
    800055ac:	6111                	addi	sp,sp,256

        # return to whatever we were doing in the kernel.
        sret
    800055ae:	10200073          	sret
    800055b2:	00000013          	nop
    800055b6:	00000013          	nop
    800055ba:	00000013          	nop

00000000800055be <plicinit>:
// the riscv Platform Level Interrupt Controller (PLIC).
//

void
plicinit(void)
{
    800055be:	1141                	addi	sp,sp,-16
    800055c0:	e406                	sd	ra,8(sp)
    800055c2:	e022                	sd	s0,0(sp)
    800055c4:	0800                	addi	s0,sp,16
  // set desired IRQ priorities non-zero (otherwise disabled).
  *(uint32*)(PLIC + UART0_IRQ*4) = 1;
    800055c6:	0c000737          	lui	a4,0xc000
    800055ca:	4785                	li	a5,1
    800055cc:	d71c                	sw	a5,40(a4)
  *(uint32*)(PLIC + VIRTIO0_IRQ*4) = 1;
    800055ce:	c35c                	sw	a5,4(a4)
}
    800055d0:	60a2                	ld	ra,8(sp)
    800055d2:	6402                	ld	s0,0(sp)
    800055d4:	0141                	addi	sp,sp,16
    800055d6:	8082                	ret

00000000800055d8 <plicinithart>:

void
plicinithart(void)
{
    800055d8:	1141                	addi	sp,sp,-16
    800055da:	e406                	sd	ra,8(sp)
    800055dc:	e022                	sd	s0,0(sp)
    800055de:	0800                	addi	s0,sp,16
  int hart = cpuid();
    800055e0:	c32fc0ef          	jal	80001a12 <cpuid>
  
  // set enable bits for this hart's S-mode
  // for the uart and virtio disk.
  *(uint32*)PLIC_SENABLE(hart) = (1 << UART0_IRQ) | (1 << VIRTIO0_IRQ);
    800055e4:	0085171b          	slliw	a4,a0,0x8
    800055e8:	0c0027b7          	lui	a5,0xc002
    800055ec:	97ba                	add	a5,a5,a4
    800055ee:	40200713          	li	a4,1026
    800055f2:	08e7a023          	sw	a4,128(a5) # c002080 <_entry-0x73ffdf80>

  // set this hart's S-mode priority threshold to 0.
  *(uint32*)PLIC_SPRIORITY(hart) = 0;
    800055f6:	00d5151b          	slliw	a0,a0,0xd
    800055fa:	0c2017b7          	lui	a5,0xc201
    800055fe:	97aa                	add	a5,a5,a0
    80005600:	0007a023          	sw	zero,0(a5) # c201000 <_entry-0x73dff000>
}
    80005604:	60a2                	ld	ra,8(sp)
    80005606:	6402                	ld	s0,0(sp)
    80005608:	0141                	addi	sp,sp,16
    8000560a:	8082                	ret

000000008000560c <plic_claim>:

// ask the PLIC what interrupt we should serve.
int
plic_claim(void)
{
    8000560c:	1141                	addi	sp,sp,-16
    8000560e:	e406                	sd	ra,8(sp)
    80005610:	e022                	sd	s0,0(sp)
    80005612:	0800                	addi	s0,sp,16
  int hart = cpuid();
    80005614:	bfefc0ef          	jal	80001a12 <cpuid>
  int irq = *(uint32*)PLIC_SCLAIM(hart);
    80005618:	00d5151b          	slliw	a0,a0,0xd
    8000561c:	0c2017b7          	lui	a5,0xc201
    80005620:	97aa                	add	a5,a5,a0
  return irq;
}
    80005622:	43c8                	lw	a0,4(a5)
    80005624:	60a2                	ld	ra,8(sp)
    80005626:	6402                	ld	s0,0(sp)
    80005628:	0141                	addi	sp,sp,16
    8000562a:	8082                	ret

000000008000562c <plic_complete>:

// tell the PLIC we've served this IRQ.
void
plic_complete(int irq)
{
    8000562c:	1101                	addi	sp,sp,-32
    8000562e:	ec06                	sd	ra,24(sp)
    80005630:	e822                	sd	s0,16(sp)
    80005632:	e426                	sd	s1,8(sp)
    80005634:	1000                	addi	s0,sp,32
    80005636:	84aa                	mv	s1,a0
  int hart = cpuid();
    80005638:	bdafc0ef          	jal	80001a12 <cpuid>
  *(uint32*)PLIC_SCLAIM(hart) = irq;
    8000563c:	00d5179b          	slliw	a5,a0,0xd
    80005640:	0c201737          	lui	a4,0xc201
    80005644:	97ba                	add	a5,a5,a4
    80005646:	c3c4                	sw	s1,4(a5)
}
    80005648:	60e2                	ld	ra,24(sp)
    8000564a:	6442                	ld	s0,16(sp)
    8000564c:	64a2                	ld	s1,8(sp)
    8000564e:	6105                	addi	sp,sp,32
    80005650:	8082                	ret

0000000080005652 <free_desc>:
}

// mark a descriptor as free.
static void
free_desc(int i)
{
    80005652:	1141                	addi	sp,sp,-16
    80005654:	e406                	sd	ra,8(sp)
    80005656:	e022                	sd	s0,0(sp)
    80005658:	0800                	addi	s0,sp,16
  if(i >= NUM)
    8000565a:	479d                	li	a5,7
    8000565c:	04a7ca63          	blt	a5,a0,800056b0 <free_desc+0x5e>
    panic("free_desc 1");
  if(disk.free[i])
    80005660:	00026797          	auipc	a5,0x26
    80005664:	9a878793          	addi	a5,a5,-1624 # 8002b008 <disk>
    80005668:	97aa                	add	a5,a5,a0
    8000566a:	0187c783          	lbu	a5,24(a5)
    8000566e:	e7b9                	bnez	a5,800056bc <free_desc+0x6a>
    panic("free_desc 2");
  disk.desc[i].addr = 0;
    80005670:	00451693          	slli	a3,a0,0x4
    80005674:	00026797          	auipc	a5,0x26
    80005678:	99478793          	addi	a5,a5,-1644 # 8002b008 <disk>
    8000567c:	6398                	ld	a4,0(a5)
    8000567e:	9736                	add	a4,a4,a3
    80005680:	00073023          	sd	zero,0(a4) # c201000 <_entry-0x73dff000>
  disk.desc[i].len = 0;
    80005684:	6398                	ld	a4,0(a5)
    80005686:	9736                	add	a4,a4,a3
    80005688:	00072423          	sw	zero,8(a4)
  disk.desc[i].flags = 0;
    8000568c:	00071623          	sh	zero,12(a4)
  disk.desc[i].next = 0;
    80005690:	00071723          	sh	zero,14(a4)
  disk.free[i] = 1;
    80005694:	97aa                	add	a5,a5,a0
    80005696:	4705                	li	a4,1
    80005698:	00e78c23          	sb	a4,24(a5)
  wakeup(&disk.free[0]);
    8000569c:	00026517          	auipc	a0,0x26
    800056a0:	98450513          	addi	a0,a0,-1660 # 8002b020 <disk+0x18>
    800056a4:	a73fc0ef          	jal	80002116 <wakeup>
}
    800056a8:	60a2                	ld	ra,8(sp)
    800056aa:	6402                	ld	s0,0(sp)
    800056ac:	0141                	addi	sp,sp,16
    800056ae:	8082                	ret
    panic("free_desc 1");
    800056b0:	00002517          	auipc	a0,0x2
    800056b4:	f4050513          	addi	a0,a0,-192 # 800075f0 <etext+0x5f0>
    800056b8:	96cfb0ef          	jal	80000824 <panic>
    panic("free_desc 2");
    800056bc:	00002517          	auipc	a0,0x2
    800056c0:	f4450513          	addi	a0,a0,-188 # 80007600 <etext+0x600>
    800056c4:	960fb0ef          	jal	80000824 <panic>

00000000800056c8 <virtio_disk_init>:
{
    800056c8:	1101                	addi	sp,sp,-32
    800056ca:	ec06                	sd	ra,24(sp)
    800056cc:	e822                	sd	s0,16(sp)
    800056ce:	e426                	sd	s1,8(sp)
    800056d0:	e04a                	sd	s2,0(sp)
    800056d2:	1000                	addi	s0,sp,32
  initlock(&disk.vdisk_lock, "virtio_disk");
    800056d4:	00002597          	auipc	a1,0x2
    800056d8:	f3c58593          	addi	a1,a1,-196 # 80007610 <etext+0x610>
    800056dc:	00026517          	auipc	a0,0x26
    800056e0:	a5450513          	addi	a0,a0,-1452 # 8002b130 <disk+0x128>
    800056e4:	cbafb0ef          	jal	80000b9e <initlock>
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    800056e8:	100017b7          	lui	a5,0x10001
    800056ec:	4398                	lw	a4,0(a5)
    800056ee:	2701                	sext.w	a4,a4
    800056f0:	747277b7          	lui	a5,0x74727
    800056f4:	97678793          	addi	a5,a5,-1674 # 74726976 <_entry-0xb8d968a>
    800056f8:	14f71863          	bne	a4,a5,80005848 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    800056fc:	100017b7          	lui	a5,0x10001
    80005700:	43dc                	lw	a5,4(a5)
    80005702:	2781                	sext.w	a5,a5
  if(*R(VIRTIO_MMIO_MAGIC_VALUE) != 0x74726976 ||
    80005704:	4709                	li	a4,2
    80005706:	14e79163          	bne	a5,a4,80005848 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000570a:	100017b7          	lui	a5,0x10001
    8000570e:	479c                	lw	a5,8(a5)
    80005710:	2781                	sext.w	a5,a5
     *R(VIRTIO_MMIO_VERSION) != 2 ||
    80005712:	12e79b63          	bne	a5,a4,80005848 <virtio_disk_init+0x180>
     *R(VIRTIO_MMIO_VENDOR_ID) != 0x554d4551){
    80005716:	100017b7          	lui	a5,0x10001
    8000571a:	47d8                	lw	a4,12(a5)
    8000571c:	2701                	sext.w	a4,a4
     *R(VIRTIO_MMIO_DEVICE_ID) != 2 ||
    8000571e:	554d47b7          	lui	a5,0x554d4
    80005722:	55178793          	addi	a5,a5,1361 # 554d4551 <_entry-0x2ab2baaf>
    80005726:	12f71163          	bne	a4,a5,80005848 <virtio_disk_init+0x180>
  *R(VIRTIO_MMIO_STATUS) = status;
    8000572a:	100017b7          	lui	a5,0x10001
    8000572e:	0607a823          	sw	zero,112(a5) # 10001070 <_entry-0x6fffef90>
  *R(VIRTIO_MMIO_STATUS) = status;
    80005732:	4705                	li	a4,1
    80005734:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005736:	470d                	li	a4,3
    80005738:	dbb8                	sw	a4,112(a5)
  uint64 features = *R(VIRTIO_MMIO_DEVICE_FEATURES);
    8000573a:	10001737          	lui	a4,0x10001
    8000573e:	4b18                	lw	a4,16(a4)
  features &= ~(1 << VIRTIO_RING_F_INDIRECT_DESC);
    80005740:	c7ffe6b7          	lui	a3,0xc7ffe
    80005744:	75f68693          	addi	a3,a3,1887 # ffffffffc7ffe75f <end+0xffffffff47fd3617>
  *R(VIRTIO_MMIO_DRIVER_FEATURES) = features;
    80005748:	8f75                	and	a4,a4,a3
    8000574a:	100016b7          	lui	a3,0x10001
    8000574e:	d298                	sw	a4,32(a3)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005750:	472d                	li	a4,11
    80005752:	dbb8                	sw	a4,112(a5)
  *R(VIRTIO_MMIO_STATUS) = status;
    80005754:	07078793          	addi	a5,a5,112
  status = *R(VIRTIO_MMIO_STATUS);
    80005758:	439c                	lw	a5,0(a5)
    8000575a:	0007891b          	sext.w	s2,a5
  if(!(status & VIRTIO_CONFIG_S_FEATURES_OK))
    8000575e:	8ba1                	andi	a5,a5,8
    80005760:	0e078a63          	beqz	a5,80005854 <virtio_disk_init+0x18c>
  *R(VIRTIO_MMIO_QUEUE_SEL) = 0;
    80005764:	100017b7          	lui	a5,0x10001
    80005768:	0207a823          	sw	zero,48(a5) # 10001030 <_entry-0x6fffefd0>
  if(*R(VIRTIO_MMIO_QUEUE_READY))
    8000576c:	43fc                	lw	a5,68(a5)
    8000576e:	2781                	sext.w	a5,a5
    80005770:	0e079863          	bnez	a5,80005860 <virtio_disk_init+0x198>
  uint32 max = *R(VIRTIO_MMIO_QUEUE_NUM_MAX);
    80005774:	100017b7          	lui	a5,0x10001
    80005778:	5bdc                	lw	a5,52(a5)
    8000577a:	2781                	sext.w	a5,a5
  if(max == 0)
    8000577c:	0e078863          	beqz	a5,8000586c <virtio_disk_init+0x1a4>
  if(max < NUM)
    80005780:	471d                	li	a4,7
    80005782:	0ef77b63          	bgeu	a4,a5,80005878 <virtio_disk_init+0x1b0>
  disk.desc = kalloc();
    80005786:	bbefb0ef          	jal	80000b44 <kalloc>
    8000578a:	00026497          	auipc	s1,0x26
    8000578e:	87e48493          	addi	s1,s1,-1922 # 8002b008 <disk>
    80005792:	e088                	sd	a0,0(s1)
  disk.avail = kalloc();
    80005794:	bb0fb0ef          	jal	80000b44 <kalloc>
    80005798:	e488                	sd	a0,8(s1)
  disk.used = kalloc();
    8000579a:	baafb0ef          	jal	80000b44 <kalloc>
    8000579e:	87aa                	mv	a5,a0
    800057a0:	e888                	sd	a0,16(s1)
  if(!disk.desc || !disk.avail || !disk.used)
    800057a2:	6088                	ld	a0,0(s1)
    800057a4:	0e050063          	beqz	a0,80005884 <virtio_disk_init+0x1bc>
    800057a8:	00026717          	auipc	a4,0x26
    800057ac:	86873703          	ld	a4,-1944(a4) # 8002b010 <disk+0x8>
    800057b0:	cb71                	beqz	a4,80005884 <virtio_disk_init+0x1bc>
    800057b2:	cbe9                	beqz	a5,80005884 <virtio_disk_init+0x1bc>
  memset(disk.desc, 0, PGSIZE);
    800057b4:	6605                	lui	a2,0x1
    800057b6:	4581                	li	a1,0
    800057b8:	d40fb0ef          	jal	80000cf8 <memset>
  memset(disk.avail, 0, PGSIZE);
    800057bc:	00026497          	auipc	s1,0x26
    800057c0:	84c48493          	addi	s1,s1,-1972 # 8002b008 <disk>
    800057c4:	6605                	lui	a2,0x1
    800057c6:	4581                	li	a1,0
    800057c8:	6488                	ld	a0,8(s1)
    800057ca:	d2efb0ef          	jal	80000cf8 <memset>
  memset(disk.used, 0, PGSIZE);
    800057ce:	6605                	lui	a2,0x1
    800057d0:	4581                	li	a1,0
    800057d2:	6888                	ld	a0,16(s1)
    800057d4:	d24fb0ef          	jal	80000cf8 <memset>
  *R(VIRTIO_MMIO_QUEUE_NUM) = NUM;
    800057d8:	100017b7          	lui	a5,0x10001
    800057dc:	4721                	li	a4,8
    800057de:	df98                	sw	a4,56(a5)
  *R(VIRTIO_MMIO_QUEUE_DESC_LOW) = (uint64)disk.desc;
    800057e0:	4098                	lw	a4,0(s1)
    800057e2:	08e7a023          	sw	a4,128(a5) # 10001080 <_entry-0x6fffef80>
  *R(VIRTIO_MMIO_QUEUE_DESC_HIGH) = (uint64)disk.desc >> 32;
    800057e6:	40d8                	lw	a4,4(s1)
    800057e8:	08e7a223          	sw	a4,132(a5)
  *R(VIRTIO_MMIO_DRIVER_DESC_LOW) = (uint64)disk.avail;
    800057ec:	649c                	ld	a5,8(s1)
    800057ee:	0007869b          	sext.w	a3,a5
    800057f2:	10001737          	lui	a4,0x10001
    800057f6:	08d72823          	sw	a3,144(a4) # 10001090 <_entry-0x6fffef70>
  *R(VIRTIO_MMIO_DRIVER_DESC_HIGH) = (uint64)disk.avail >> 32;
    800057fa:	9781                	srai	a5,a5,0x20
    800057fc:	08f72a23          	sw	a5,148(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_LOW) = (uint64)disk.used;
    80005800:	689c                	ld	a5,16(s1)
    80005802:	0007869b          	sext.w	a3,a5
    80005806:	0ad72023          	sw	a3,160(a4)
  *R(VIRTIO_MMIO_DEVICE_DESC_HIGH) = (uint64)disk.used >> 32;
    8000580a:	9781                	srai	a5,a5,0x20
    8000580c:	0af72223          	sw	a5,164(a4)
  *R(VIRTIO_MMIO_QUEUE_READY) = 0x1;
    80005810:	4785                	li	a5,1
    80005812:	c37c                	sw	a5,68(a4)
    disk.free[i] = 1;
    80005814:	00f48c23          	sb	a5,24(s1)
    80005818:	00f48ca3          	sb	a5,25(s1)
    8000581c:	00f48d23          	sb	a5,26(s1)
    80005820:	00f48da3          	sb	a5,27(s1)
    80005824:	00f48e23          	sb	a5,28(s1)
    80005828:	00f48ea3          	sb	a5,29(s1)
    8000582c:	00f48f23          	sb	a5,30(s1)
    80005830:	00f48fa3          	sb	a5,31(s1)
  status |= VIRTIO_CONFIG_S_DRIVER_OK;
    80005834:	00496913          	ori	s2,s2,4
  *R(VIRTIO_MMIO_STATUS) = status;
    80005838:	07272823          	sw	s2,112(a4)
}
    8000583c:	60e2                	ld	ra,24(sp)
    8000583e:	6442                	ld	s0,16(sp)
    80005840:	64a2                	ld	s1,8(sp)
    80005842:	6902                	ld	s2,0(sp)
    80005844:	6105                	addi	sp,sp,32
    80005846:	8082                	ret
    panic("could not find virtio disk");
    80005848:	00002517          	auipc	a0,0x2
    8000584c:	dd850513          	addi	a0,a0,-552 # 80007620 <etext+0x620>
    80005850:	fd5fa0ef          	jal	80000824 <panic>
    panic("virtio disk FEATURES_OK unset");
    80005854:	00002517          	auipc	a0,0x2
    80005858:	dec50513          	addi	a0,a0,-532 # 80007640 <etext+0x640>
    8000585c:	fc9fa0ef          	jal	80000824 <panic>
    panic("virtio disk should not be ready");
    80005860:	00002517          	auipc	a0,0x2
    80005864:	e0050513          	addi	a0,a0,-512 # 80007660 <etext+0x660>
    80005868:	fbdfa0ef          	jal	80000824 <panic>
    panic("virtio disk has no queue 0");
    8000586c:	00002517          	auipc	a0,0x2
    80005870:	e1450513          	addi	a0,a0,-492 # 80007680 <etext+0x680>
    80005874:	fb1fa0ef          	jal	80000824 <panic>
    panic("virtio disk max queue too short");
    80005878:	00002517          	auipc	a0,0x2
    8000587c:	e2850513          	addi	a0,a0,-472 # 800076a0 <etext+0x6a0>
    80005880:	fa5fa0ef          	jal	80000824 <panic>
    panic("virtio disk kalloc");
    80005884:	00002517          	auipc	a0,0x2
    80005888:	e3c50513          	addi	a0,a0,-452 # 800076c0 <etext+0x6c0>
    8000588c:	f99fa0ef          	jal	80000824 <panic>

0000000080005890 <virtio_disk_rw>:
  return 0;
}

void
virtio_disk_rw(struct buf *b, int write)
{
    80005890:	711d                	addi	sp,sp,-96
    80005892:	ec86                	sd	ra,88(sp)
    80005894:	e8a2                	sd	s0,80(sp)
    80005896:	e4a6                	sd	s1,72(sp)
    80005898:	e0ca                	sd	s2,64(sp)
    8000589a:	fc4e                	sd	s3,56(sp)
    8000589c:	f852                	sd	s4,48(sp)
    8000589e:	f456                	sd	s5,40(sp)
    800058a0:	f05a                	sd	s6,32(sp)
    800058a2:	ec5e                	sd	s7,24(sp)
    800058a4:	e862                	sd	s8,16(sp)
    800058a6:	1080                	addi	s0,sp,96
    800058a8:	89aa                	mv	s3,a0
    800058aa:	8b2e                	mv	s6,a1
  uint64 sector = b->blockno * (BSIZE / 512);
    800058ac:	00c52b83          	lw	s7,12(a0)
    800058b0:	001b9b9b          	slliw	s7,s7,0x1
    800058b4:	1b82                	slli	s7,s7,0x20
    800058b6:	020bdb93          	srli	s7,s7,0x20

  acquire(&disk.vdisk_lock);
    800058ba:	00026517          	auipc	a0,0x26
    800058be:	87650513          	addi	a0,a0,-1930 # 8002b130 <disk+0x128>
    800058c2:	b66fb0ef          	jal	80000c28 <acquire>
  for(int i = 0; i < NUM; i++){
    800058c6:	44a1                	li	s1,8
      disk.free[i] = 0;
    800058c8:	00025a97          	auipc	s5,0x25
    800058cc:	740a8a93          	addi	s5,s5,1856 # 8002b008 <disk>
  for(int i = 0; i < 3; i++){
    800058d0:	4a0d                	li	s4,3
    idx[i] = alloc_desc();
    800058d2:	5c7d                	li	s8,-1
    800058d4:	a095                	j	80005938 <virtio_disk_rw+0xa8>
      disk.free[i] = 0;
    800058d6:	00fa8733          	add	a4,s5,a5
    800058da:	00070c23          	sb	zero,24(a4)
    idx[i] = alloc_desc();
    800058de:	c19c                	sw	a5,0(a1)
    if(idx[i] < 0){
    800058e0:	0207c563          	bltz	a5,8000590a <virtio_disk_rw+0x7a>
  for(int i = 0; i < 3; i++){
    800058e4:	2905                	addiw	s2,s2,1
    800058e6:	0611                	addi	a2,a2,4 # 1004 <_entry-0x7fffeffc>
    800058e8:	05490c63          	beq	s2,s4,80005940 <virtio_disk_rw+0xb0>
    idx[i] = alloc_desc();
    800058ec:	85b2                	mv	a1,a2
  for(int i = 0; i < NUM; i++){
    800058ee:	00025717          	auipc	a4,0x25
    800058f2:	71a70713          	addi	a4,a4,1818 # 8002b008 <disk>
    800058f6:	4781                	li	a5,0
    if(disk.free[i]){
    800058f8:	01874683          	lbu	a3,24(a4)
    800058fc:	fee9                	bnez	a3,800058d6 <virtio_disk_rw+0x46>
  for(int i = 0; i < NUM; i++){
    800058fe:	2785                	addiw	a5,a5,1
    80005900:	0705                	addi	a4,a4,1
    80005902:	fe979be3          	bne	a5,s1,800058f8 <virtio_disk_rw+0x68>
    idx[i] = alloc_desc();
    80005906:	0185a023          	sw	s8,0(a1)
      for(int j = 0; j < i; j++)
    8000590a:	01205d63          	blez	s2,80005924 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    8000590e:	fa042503          	lw	a0,-96(s0)
    80005912:	d41ff0ef          	jal	80005652 <free_desc>
      for(int j = 0; j < i; j++)
    80005916:	4785                	li	a5,1
    80005918:	0127d663          	bge	a5,s2,80005924 <virtio_disk_rw+0x94>
        free_desc(idx[j]);
    8000591c:	fa442503          	lw	a0,-92(s0)
    80005920:	d33ff0ef          	jal	80005652 <free_desc>
  int idx[3];
  while(1){
    if(alloc3_desc(idx) == 0) {
      break;
    }
    sleep(&disk.free[0], &disk.vdisk_lock);
    80005924:	00026597          	auipc	a1,0x26
    80005928:	80c58593          	addi	a1,a1,-2036 # 8002b130 <disk+0x128>
    8000592c:	00025517          	auipc	a0,0x25
    80005930:	6f450513          	addi	a0,a0,1780 # 8002b020 <disk+0x18>
    80005934:	f96fc0ef          	jal	800020ca <sleep>
  for(int i = 0; i < 3; i++){
    80005938:	fa040613          	addi	a2,s0,-96
    8000593c:	4901                	li	s2,0
    8000593e:	b77d                	j	800058ec <virtio_disk_rw+0x5c>
  }

  // format the three descriptors.
  // qemu's virtio-blk.c reads them.

  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    80005940:	fa042503          	lw	a0,-96(s0)
    80005944:	00451693          	slli	a3,a0,0x4

  if(write)
    80005948:	00025797          	auipc	a5,0x25
    8000594c:	6c078793          	addi	a5,a5,1728 # 8002b008 <disk>
    80005950:	00451713          	slli	a4,a0,0x4
    80005954:	0a070713          	addi	a4,a4,160
    80005958:	973e                	add	a4,a4,a5
    8000595a:	01603633          	snez	a2,s6
    8000595e:	c710                	sw	a2,8(a4)
    buf0->type = VIRTIO_BLK_T_OUT; // write the disk
  else
    buf0->type = VIRTIO_BLK_T_IN; // read the disk
  buf0->reserved = 0;
    80005960:	00072623          	sw	zero,12(a4)
  buf0->sector = sector;
    80005964:	01773823          	sd	s7,16(a4)

  disk.desc[idx[0]].addr = (uint64) buf0;
    80005968:	6398                	ld	a4,0(a5)
    8000596a:	9736                	add	a4,a4,a3
  struct virtio_blk_req *buf0 = &disk.ops[idx[0]];
    8000596c:	0a868613          	addi	a2,a3,168 # 100010a8 <_entry-0x6fffef58>
    80005970:	963e                	add	a2,a2,a5
  disk.desc[idx[0]].addr = (uint64) buf0;
    80005972:	e310                	sd	a2,0(a4)
  disk.desc[idx[0]].len = sizeof(struct virtio_blk_req);
    80005974:	6390                	ld	a2,0(a5)
    80005976:	00d60833          	add	a6,a2,a3
    8000597a:	4741                	li	a4,16
    8000597c:	00e82423          	sw	a4,8(a6)
  disk.desc[idx[0]].flags = VRING_DESC_F_NEXT;
    80005980:	4585                	li	a1,1
    80005982:	00b81623          	sh	a1,12(a6)
  disk.desc[idx[0]].next = idx[1];
    80005986:	fa442703          	lw	a4,-92(s0)
    8000598a:	00e81723          	sh	a4,14(a6)

  disk.desc[idx[1]].addr = (uint64) b->data;
    8000598e:	0712                	slli	a4,a4,0x4
    80005990:	963a                	add	a2,a2,a4
    80005992:	05898813          	addi	a6,s3,88
    80005996:	01063023          	sd	a6,0(a2)
  disk.desc[idx[1]].len = BSIZE;
    8000599a:	0007b883          	ld	a7,0(a5)
    8000599e:	9746                	add	a4,a4,a7
    800059a0:	40000613          	li	a2,1024
    800059a4:	c710                	sw	a2,8(a4)
  if(write)
    800059a6:	001b3613          	seqz	a2,s6
    800059aa:	0016161b          	slliw	a2,a2,0x1
    disk.desc[idx[1]].flags = 0; // device reads b->data
  else
    disk.desc[idx[1]].flags = VRING_DESC_F_WRITE; // device writes b->data
  disk.desc[idx[1]].flags |= VRING_DESC_F_NEXT;
    800059ae:	8e4d                	or	a2,a2,a1
    800059b0:	00c71623          	sh	a2,12(a4)
  disk.desc[idx[1]].next = idx[2];
    800059b4:	fa842603          	lw	a2,-88(s0)
    800059b8:	00c71723          	sh	a2,14(a4)

  disk.info[idx[0]].status = 0xff; // device writes 0 on success
    800059bc:	00451813          	slli	a6,a0,0x4
    800059c0:	02080813          	addi	a6,a6,32
    800059c4:	983e                	add	a6,a6,a5
    800059c6:	577d                	li	a4,-1
    800059c8:	00e80823          	sb	a4,16(a6)
  disk.desc[idx[2]].addr = (uint64) &disk.info[idx[0]].status;
    800059cc:	0612                	slli	a2,a2,0x4
    800059ce:	98b2                	add	a7,a7,a2
    800059d0:	03068713          	addi	a4,a3,48
    800059d4:	973e                	add	a4,a4,a5
    800059d6:	00e8b023          	sd	a4,0(a7)
  disk.desc[idx[2]].len = 1;
    800059da:	6398                	ld	a4,0(a5)
    800059dc:	9732                	add	a4,a4,a2
    800059de:	c70c                	sw	a1,8(a4)
  disk.desc[idx[2]].flags = VRING_DESC_F_WRITE; // device writes the status
    800059e0:	4689                	li	a3,2
    800059e2:	00d71623          	sh	a3,12(a4)
  disk.desc[idx[2]].next = 0;
    800059e6:	00071723          	sh	zero,14(a4)

  // record struct buf for virtio_disk_intr().
  b->disk = 1;
    800059ea:	00b9a223          	sw	a1,4(s3)
  disk.info[idx[0]].b = b;
    800059ee:	01383423          	sd	s3,8(a6)

  // tell the device the first index in our chain of descriptors.
  disk.avail->ring[disk.avail->idx % NUM] = idx[0];
    800059f2:	6794                	ld	a3,8(a5)
    800059f4:	0026d703          	lhu	a4,2(a3)
    800059f8:	8b1d                	andi	a4,a4,7
    800059fa:	0706                	slli	a4,a4,0x1
    800059fc:	96ba                	add	a3,a3,a4
    800059fe:	00a69223          	sh	a0,4(a3)

  __sync_synchronize();
    80005a02:	0330000f          	fence	rw,rw

  // tell the device another avail ring entry is available.
  disk.avail->idx += 1; // not % NUM ...
    80005a06:	6798                	ld	a4,8(a5)
    80005a08:	00275783          	lhu	a5,2(a4)
    80005a0c:	2785                	addiw	a5,a5,1
    80005a0e:	00f71123          	sh	a5,2(a4)

  __sync_synchronize();
    80005a12:	0330000f          	fence	rw,rw

  *R(VIRTIO_MMIO_QUEUE_NOTIFY) = 0; // value is queue number
    80005a16:	100017b7          	lui	a5,0x10001
    80005a1a:	0407a823          	sw	zero,80(a5) # 10001050 <_entry-0x6fffefb0>

  // Wait for virtio_disk_intr() to say request has finished.
  while(b->disk == 1) {
    80005a1e:	0049a783          	lw	a5,4(s3)
    sleep(b, &disk.vdisk_lock);
    80005a22:	00025917          	auipc	s2,0x25
    80005a26:	70e90913          	addi	s2,s2,1806 # 8002b130 <disk+0x128>
  while(b->disk == 1) {
    80005a2a:	84ae                	mv	s1,a1
    80005a2c:	00b79a63          	bne	a5,a1,80005a40 <virtio_disk_rw+0x1b0>
    sleep(b, &disk.vdisk_lock);
    80005a30:	85ca                	mv	a1,s2
    80005a32:	854e                	mv	a0,s3
    80005a34:	e96fc0ef          	jal	800020ca <sleep>
  while(b->disk == 1) {
    80005a38:	0049a783          	lw	a5,4(s3)
    80005a3c:	fe978ae3          	beq	a5,s1,80005a30 <virtio_disk_rw+0x1a0>
  }

  disk.info[idx[0]].b = 0;
    80005a40:	fa042903          	lw	s2,-96(s0)
    80005a44:	00491713          	slli	a4,s2,0x4
    80005a48:	02070713          	addi	a4,a4,32
    80005a4c:	00025797          	auipc	a5,0x25
    80005a50:	5bc78793          	addi	a5,a5,1468 # 8002b008 <disk>
    80005a54:	97ba                	add	a5,a5,a4
    80005a56:	0007b423          	sd	zero,8(a5)
    int flag = disk.desc[i].flags;
    80005a5a:	00025997          	auipc	s3,0x25
    80005a5e:	5ae98993          	addi	s3,s3,1454 # 8002b008 <disk>
    80005a62:	00491713          	slli	a4,s2,0x4
    80005a66:	0009b783          	ld	a5,0(s3)
    80005a6a:	97ba                	add	a5,a5,a4
    80005a6c:	00c7d483          	lhu	s1,12(a5)
    int nxt = disk.desc[i].next;
    80005a70:	854a                	mv	a0,s2
    80005a72:	00e7d903          	lhu	s2,14(a5)
    free_desc(i);
    80005a76:	bddff0ef          	jal	80005652 <free_desc>
    if(flag & VRING_DESC_F_NEXT)
    80005a7a:	8885                	andi	s1,s1,1
    80005a7c:	f0fd                	bnez	s1,80005a62 <virtio_disk_rw+0x1d2>
  free_chain(idx[0]);

  release(&disk.vdisk_lock);
    80005a7e:	00025517          	auipc	a0,0x25
    80005a82:	6b250513          	addi	a0,a0,1714 # 8002b130 <disk+0x128>
    80005a86:	a36fb0ef          	jal	80000cbc <release>
}
    80005a8a:	60e6                	ld	ra,88(sp)
    80005a8c:	6446                	ld	s0,80(sp)
    80005a8e:	64a6                	ld	s1,72(sp)
    80005a90:	6906                	ld	s2,64(sp)
    80005a92:	79e2                	ld	s3,56(sp)
    80005a94:	7a42                	ld	s4,48(sp)
    80005a96:	7aa2                	ld	s5,40(sp)
    80005a98:	7b02                	ld	s6,32(sp)
    80005a9a:	6be2                	ld	s7,24(sp)
    80005a9c:	6c42                	ld	s8,16(sp)
    80005a9e:	6125                	addi	sp,sp,96
    80005aa0:	8082                	ret

0000000080005aa2 <virtio_disk_intr>:

void
virtio_disk_intr()
{
    80005aa2:	1101                	addi	sp,sp,-32
    80005aa4:	ec06                	sd	ra,24(sp)
    80005aa6:	e822                	sd	s0,16(sp)
    80005aa8:	e426                	sd	s1,8(sp)
    80005aaa:	1000                	addi	s0,sp,32
  acquire(&disk.vdisk_lock);
    80005aac:	00025497          	auipc	s1,0x25
    80005ab0:	55c48493          	addi	s1,s1,1372 # 8002b008 <disk>
    80005ab4:	00025517          	auipc	a0,0x25
    80005ab8:	67c50513          	addi	a0,a0,1660 # 8002b130 <disk+0x128>
    80005abc:	96cfb0ef          	jal	80000c28 <acquire>
  // we've seen this interrupt, which the following line does.
  // this may race with the device writing new entries to
  // the "used" ring, in which case we may process the new
  // completion entries in this interrupt, and have nothing to do
  // in the next interrupt, which is harmless.
  *R(VIRTIO_MMIO_INTERRUPT_ACK) = *R(VIRTIO_MMIO_INTERRUPT_STATUS) & 0x3;
    80005ac0:	100017b7          	lui	a5,0x10001
    80005ac4:	53bc                	lw	a5,96(a5)
    80005ac6:	8b8d                	andi	a5,a5,3
    80005ac8:	10001737          	lui	a4,0x10001
    80005acc:	d37c                	sw	a5,100(a4)

  __sync_synchronize();
    80005ace:	0330000f          	fence	rw,rw

  // the device increments disk.used->idx when it
  // adds an entry to the used ring.

  while(disk.used_idx != disk.used->idx){
    80005ad2:	689c                	ld	a5,16(s1)
    80005ad4:	0204d703          	lhu	a4,32(s1)
    80005ad8:	0027d783          	lhu	a5,2(a5) # 10001002 <_entry-0x6fffeffe>
    80005adc:	04f70863          	beq	a4,a5,80005b2c <virtio_disk_intr+0x8a>
    __sync_synchronize();
    80005ae0:	0330000f          	fence	rw,rw
    int id = disk.used->ring[disk.used_idx % NUM].id;
    80005ae4:	6898                	ld	a4,16(s1)
    80005ae6:	0204d783          	lhu	a5,32(s1)
    80005aea:	8b9d                	andi	a5,a5,7
    80005aec:	078e                	slli	a5,a5,0x3
    80005aee:	97ba                	add	a5,a5,a4
    80005af0:	43dc                	lw	a5,4(a5)

    if(disk.info[id].status != 0)
    80005af2:	00479713          	slli	a4,a5,0x4
    80005af6:	02070713          	addi	a4,a4,32 # 10001020 <_entry-0x6fffefe0>
    80005afa:	9726                	add	a4,a4,s1
    80005afc:	01074703          	lbu	a4,16(a4)
    80005b00:	e329                	bnez	a4,80005b42 <virtio_disk_intr+0xa0>
      panic("virtio_disk_intr status");

    struct buf *b = disk.info[id].b;
    80005b02:	0792                	slli	a5,a5,0x4
    80005b04:	02078793          	addi	a5,a5,32
    80005b08:	97a6                	add	a5,a5,s1
    80005b0a:	6788                	ld	a0,8(a5)
    b->disk = 0;   // disk is done with buf
    80005b0c:	00052223          	sw	zero,4(a0)
    wakeup(b);
    80005b10:	e06fc0ef          	jal	80002116 <wakeup>

    disk.used_idx += 1;
    80005b14:	0204d783          	lhu	a5,32(s1)
    80005b18:	2785                	addiw	a5,a5,1
    80005b1a:	17c2                	slli	a5,a5,0x30
    80005b1c:	93c1                	srli	a5,a5,0x30
    80005b1e:	02f49023          	sh	a5,32(s1)
  while(disk.used_idx != disk.used->idx){
    80005b22:	6898                	ld	a4,16(s1)
    80005b24:	00275703          	lhu	a4,2(a4)
    80005b28:	faf71ce3          	bne	a4,a5,80005ae0 <virtio_disk_intr+0x3e>
  }

  release(&disk.vdisk_lock);
    80005b2c:	00025517          	auipc	a0,0x25
    80005b30:	60450513          	addi	a0,a0,1540 # 8002b130 <disk+0x128>
    80005b34:	988fb0ef          	jal	80000cbc <release>
}
    80005b38:	60e2                	ld	ra,24(sp)
    80005b3a:	6442                	ld	s0,16(sp)
    80005b3c:	64a2                	ld	s1,8(sp)
    80005b3e:	6105                	addi	sp,sp,32
    80005b40:	8082                	ret
      panic("virtio_disk_intr status");
    80005b42:	00002517          	auipc	a0,0x2
    80005b46:	b9650513          	addi	a0,a0,-1130 # 800076d8 <etext+0x6d8>
    80005b4a:	cdbfa0ef          	jal	80000824 <panic>
	...

0000000080006000 <_trampoline>:
    80006000:	14051073          	csrw	sscratch,a0
    80006004:	02000537          	lui	a0,0x2000
    80006008:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    8000600a:	0536                	slli	a0,a0,0xd
    8000600c:	02153423          	sd	ra,40(a0)
    80006010:	02253823          	sd	sp,48(a0)
    80006014:	02353c23          	sd	gp,56(a0)
    80006018:	04453023          	sd	tp,64(a0)
    8000601c:	04553423          	sd	t0,72(a0)
    80006020:	04653823          	sd	t1,80(a0)
    80006024:	04753c23          	sd	t2,88(a0)
    80006028:	f120                	sd	s0,96(a0)
    8000602a:	f524                	sd	s1,104(a0)
    8000602c:	fd2c                	sd	a1,120(a0)
    8000602e:	e150                	sd	a2,128(a0)
    80006030:	e554                	sd	a3,136(a0)
    80006032:	e958                	sd	a4,144(a0)
    80006034:	ed5c                	sd	a5,152(a0)
    80006036:	0b053023          	sd	a6,160(a0)
    8000603a:	0b153423          	sd	a7,168(a0)
    8000603e:	0b253823          	sd	s2,176(a0)
    80006042:	0b353c23          	sd	s3,184(a0)
    80006046:	0d453023          	sd	s4,192(a0)
    8000604a:	0d553423          	sd	s5,200(a0)
    8000604e:	0d653823          	sd	s6,208(a0)
    80006052:	0d753c23          	sd	s7,216(a0)
    80006056:	0f853023          	sd	s8,224(a0)
    8000605a:	0f953423          	sd	s9,232(a0)
    8000605e:	0fa53823          	sd	s10,240(a0)
    80006062:	0fb53c23          	sd	s11,248(a0)
    80006066:	11c53023          	sd	t3,256(a0)
    8000606a:	11d53423          	sd	t4,264(a0)
    8000606e:	11e53823          	sd	t5,272(a0)
    80006072:	11f53c23          	sd	t6,280(a0)
    80006076:	140022f3          	csrr	t0,sscratch
    8000607a:	06553823          	sd	t0,112(a0)
    8000607e:	00853103          	ld	sp,8(a0)
    80006082:	02053203          	ld	tp,32(a0)
    80006086:	01053283          	ld	t0,16(a0)
    8000608a:	00053303          	ld	t1,0(a0)
    8000608e:	12000073          	sfence.vma
    80006092:	18031073          	csrw	satp,t1
    80006096:	12000073          	sfence.vma
    8000609a:	9282                	jalr	t0

000000008000609c <userret>:
    8000609c:	12000073          	sfence.vma
    800060a0:	18051073          	csrw	satp,a0
    800060a4:	12000073          	sfence.vma
    800060a8:	02000537          	lui	a0,0x2000
    800060ac:	357d                	addiw	a0,a0,-1 # 1ffffff <_entry-0x7e000001>
    800060ae:	0536                	slli	a0,a0,0xd
    800060b0:	02853083          	ld	ra,40(a0)
    800060b4:	03053103          	ld	sp,48(a0)
    800060b8:	03853183          	ld	gp,56(a0)
    800060bc:	04053203          	ld	tp,64(a0)
    800060c0:	04853283          	ld	t0,72(a0)
    800060c4:	05053303          	ld	t1,80(a0)
    800060c8:	05853383          	ld	t2,88(a0)
    800060cc:	7120                	ld	s0,96(a0)
    800060ce:	7524                	ld	s1,104(a0)
    800060d0:	7d2c                	ld	a1,120(a0)
    800060d2:	6150                	ld	a2,128(a0)
    800060d4:	6554                	ld	a3,136(a0)
    800060d6:	6958                	ld	a4,144(a0)
    800060d8:	6d5c                	ld	a5,152(a0)
    800060da:	0a053803          	ld	a6,160(a0)
    800060de:	0a853883          	ld	a7,168(a0)
    800060e2:	0b053903          	ld	s2,176(a0)
    800060e6:	0b853983          	ld	s3,184(a0)
    800060ea:	0c053a03          	ld	s4,192(a0)
    800060ee:	0c853a83          	ld	s5,200(a0)
    800060f2:	0d053b03          	ld	s6,208(a0)
    800060f6:	0d853b83          	ld	s7,216(a0)
    800060fa:	0e053c03          	ld	s8,224(a0)
    800060fe:	0e853c83          	ld	s9,232(a0)
    80006102:	0f053d03          	ld	s10,240(a0)
    80006106:	0f853d83          	ld	s11,248(a0)
    8000610a:	10053e03          	ld	t3,256(a0)
    8000610e:	10853e83          	ld	t4,264(a0)
    80006112:	11053f03          	ld	t5,272(a0)
    80006116:	11853f83          	ld	t6,280(a0)
    8000611a:	7928                	ld	a0,112(a0)
    8000611c:	10200073          	sret
	...
