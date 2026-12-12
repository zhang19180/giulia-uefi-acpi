/*
 * OnePlus giulia (Ace 5 / 13R) - SM8650 (Lanai) DSDT
 *
 * This is the hand-maintained source of DSDT.aml.  Build it with:
 *
 *   iasl -tc DSDT.asl
 *
 * Addresses come from the upstream device tree
 * (arch/arm64/boot/dts/qcom/sm8650.dtsi, sm8650-oneplus-giulia.dts).
 *
 * Only devices that are actually reachable by Windows are described here:
 *
 *   CPU0..CPU7  ACPI0007 processor containers (paired with the MADT)
 *   UFS0        QCOM24A5, the internal UFS 2.x/3.x controller
 *   SDC0        QCOM22D1, the (unused) SD card controller - kept for the
 *               Windows SD host stack so it does not probe a phantom device
 *   PCI0/PCI1   the two PCIe root complexes (PNP0A08/PNP0A03)
 *   SMMU        ARM SMMU-500 (PNP0C02 "system resource") so the HAL can see
 *               the IOMMU even without IORT
 *   GIO0        TLMM pin controller (QCOM2501)
 *   UART        debug UART (QCOM1A16), also referenced by SPCR/DBG2
 *
 * Devices deliberately *not* described yet:
 *   SPMI/PMIC, thermal zones, battery, touchscreen, charging - they need
 *   per-device _DSM/_CRS work and are not required to reach WinPE.
 *
 * _STA policy: return 0x0F for devices that do not have _DEP or power
 * resources (Windows expects the "present + enabled + functioning" bits with
 * bit 2 cleared, which is 0x0B; 0x0F only for containers that are always on).
 */
DefinitionBlock ("DSDT.aml", "DSDT", 2, "QCOM  ", "SM8650  ", 0x00008650)
{
    Scope (\_SB)
    {
        /*
         * ------------------------------------------------------------------
         * Processors
         * ------------------------------------------------------------------
         */
        Device (CPU0)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 0)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU1)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 1)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU2)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 2)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU3)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 3)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU4)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 4)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU5)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 5)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU6)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 6)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        Device (CPU7)
        {
            Name (_HID, "ACPI0007")
            Name (_UID, 7)
            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        /*
         * ------------------------------------------------------------------
         * UFS host controller
         *
         * sm8650.dtsi: ufshc@1d84000, SPI 265 (== GSI 0xE9 after the
         * "SPI - 136" left shift Windows applies on ARM64).
         * The child DEV0 with _ADR 0x10 is the UFS device well known LUN.
         * ------------------------------------------------------------------
         */
        Device (UFS0)
        {
            Name (_HID, "QCOM24A5")
            Name (_UID, Zero)
            Name (_CCA, One)

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    Memory32Fixed (ReadWrite, 0x01D84000, 0x00015000)
                    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive) { 0x000000E9 }
                })
                Return (RBUF)
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }

            Device (DEV0)
            {
                Name (_ADR, 0x10)
                Method (_STA, 0, NotSerialized) { Return (0x0B) }
                Method (_RMV, 0, NotSerialized) { Return (Zero) }
            }
        }

        /*
         * ------------------------------------------------------------------
         * PCIe root complex 0  (Wi-Fi, segment 0)
         *
         * sm8650.dtsi: pcie@1c00000
         *   parf      0x01C00000
         *   ECAM      0x60100000, bus 0x00..0x0F   (see MCFG)
         *   bus window 0x60200000..0x602FFFFF (I/O)
         *              0x60300000..0x63FFFFFF (32-bit memory, non-prefetch)
         *   INTx      SPI 149..152 -> GSI 0x95..0x98
         *
         * _CBA is mandatory for PNP0A08 on ACPI 5.0+: Windows uses it to find
         * the ECAM window instead of relying on MCFG alone.
         * ------------------------------------------------------------------
         */
        Device (PCI0)
        {
            Method (MCOK, 0, NotSerialized) { Return (0x0F) }   /* stub: memory-ok check */
            Name (_HID, EisaId ("PNP0A08"))
            Name (_CID, EisaId ("PNP0A03"))
            Name (_UID, Zero)
            Name (_SEG, Zero)
            Name (_BBN, Zero)
            Name (_CCA, One)

            Method (_CBA, 0, NotSerialized) { Return (0x60100000) }

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    WordBusNumber (ResourceProducer, MinFixed, MaxFixed, PosDecode,
                        0x0000,             // Granularity
                        0x0000,             // Address Minimum (Bus 0)
                        0x000F,             // Address Maximum (Bus 15)
                        0x0000,             // Address Translation
                        0x0010,             // Address Length
                        ,, )
                    Memory32Fixed (ReadWrite, 0x60100000, 0x00100000)  // ECAM
                    DWordIO (ResourceProducer, MinFixed, MaxFixed, PosDecode, EntireRange,
                        0x00000000,         // Granularity
                        0x00000000,         // Address Minimum
                        0x000FFFFF,         // Address Maximum
                        0x60200000,         // Address Translation -> 0x60200000
                        0x00100000,         // Address Length
                        ,, , TypeTranslation, )
                    DWordMemory (ResourceProducer, PosDecode, MinFixed, MaxFixed, NonCacheable, ReadWrite,
                        0x00000000,         // Granularity
                        0x60300000,         // Address Minimum
                        0x63FFFFFF,         // Address Maximum
                        0x00000000,         // Address Translation
                        0x03D00000,         // Address Length
                        ,, , AddressRangeMemory, TypeStatic)
                })
                Return (RBUF)
            }

            Method (_PRT, 0, NotSerialized)  // PCI routing table
            {
                Return (Package (0x04)
                {
                    Package (0x04) { 0xFFFF, Zero,  Zero, 0x95 },
                    Package (0x04) { 0xFFFF, One,   Zero, 0x96 },
                    Package (0x04) { 0xFFFF, 0x02,  Zero, 0x97 },
                    Package (0x04) { 0xFFFF, 0x03,  Zero, 0x98 }
                })
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        /*
         * ------------------------------------------------------------------
         * PCIe root complex 1  (USB-C / dock, segment 1)
         *
         * sm8650.dtsi: pcie@1c08000
         *   parf      0x01C08000
         *   ECAM      0x40100000, bus 0x00..0xFF   (see MCFG)
         *   bus window 0x40200000..0x402FFFFF (I/O)
         *              0x40300000..0x43FFFFFF (32-bit memory, non-prefetch)
         *   INTx      SPI 434..439 -> GSI 0x1B2..  (only INTA/INTB/D/C used)
         * ------------------------------------------------------------------
         */
        Device (PCI1)
        {
            Name (_HID, EisaId ("PNP0A08"))
            Name (_CID, EisaId ("PNP0A03"))
            Name (_UID, One)
            Name (_SEG, One)
            Name (_BBN, Zero)
            Name (_CCA, One)

            Method (_CBA, 0, NotSerialized) { Return (0x40100000) }

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    WordBusNumber (ResourceProducer, MinFixed, MaxFixed, PosDecode,
                        0x0000,             // Granularity
                        0x0000,             // Address Minimum
                        0x00FF,             // Address Maximum
                        0x0000,             // Address Translation
                        0x0100,             // Address Length
                        ,, )
                    Memory32Fixed (ReadWrite, 0x40100000, 0x00100000)  // ECAM
                    DWordIO (ResourceProducer, MinFixed, MaxFixed, PosDecode, EntireRange,
                        0x00000000,
                        0x00000000,
                        0x000FFFFF,
                        0x40200000,
                        0x00100000,
                        ,, , TypeTranslation, )
                    DWordMemory (ResourceProducer, PosDecode, MinFixed, MaxFixed, NonCacheable, ReadWrite,
                        0x00000000,
                        0x40300000,
                        0x43FFFFFF,
                        0x00000000,
                        0x03D00000,
                        ,, , AddressRangeMemory, TypeStatic)
                })
                Return (RBUF)
            }

            /*
             * sm8650.dtsi: INTx = SPI 434 ISR-lines for INTA..INTD of PCI1.
             * GSI = SPI - 136 (ARM64), so 434 -> 0x12A.
             */
            Method (_PRT, 0, NotSerialized)
            {
                Return (Package (0x04)
                {
                    Package (0x04) { 0xFFFF, Zero,  Zero, 0x12A },
                    Package (0x04) { 0xFFFF, One,   Zero, 0x12B },
                    Package (0x04) { 0xFFFF, 0x02,  Zero, 0x12E },
                    Package (0x04) { 0xFFFF, 0x03,  Zero, 0x12F }
                })
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        /*
         * ------------------------------------------------------------------
         * Application SMMU-500
         *
         * sm8650.dtsi: iommu@15000000, GIC SPI 65.. => GSI 65 - 136 is
         * negative, the SMMU global interrupt is a PPI-less SPI line that is
         * described in IORT.  Here it is only exported as a BIOS-owned MMIO
         * range so that Windows HAL pokes the right registers when it builds
         * the page tables, but does not attach the device to a driver we do
         * not ship (hence DeviceClass = reserved).
         *
         * HID PNP0C02 = "Generic system resources"; the first descriptor is
         * a QWordSpace so >4 GiB ranges stay describable.
         * ------------------------------------------------------------------
         */
        Device (SMMU)
        {
            Name (_HID, EisaId ("PNP0C02"))
            Name (_UID, 0x08)
            Name (_CCA, One)

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    QWordMemory (ResourceProducer, PosDecode, MinFixed, MaxFixed,
                        NonCacheable, ReadWrite,
                        0x00000000,         // Granularity
                        0x15000000,         // Range Minimum
                        0x15FFFFFF,         // Range Maximum
                        0x00000000,         // Translation Offset
                        0x01000000,         // Length
                        ,, , AddressRangeMemory, TypeStatic)
                })
                Return (RBUF)
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        /*
         * ------------------------------------------------------------------
         * TLMM GPIO controller
         *
         * sm8650.dtsi: pinctrl@f100000, 211 GPIOs, GIC SPI 208.
         * ------------------------------------------------------------------
         */
        Device (GIO0)
        {
            Name (_HID, "QCOM2501")
            Name (_UID, Zero)
            Name (_CCA, Zero)

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    Memory32Fixed (ReadWrite, 0x0F100000, 0x00300000)
                    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive) { 0x000000D0 }
                })
                Return (RBUF)
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }

        /*
         * ------------------------------------------------------------------
         * Debug UART (SE7 at 0x089C0000, GIC SPI 462 -> GSI 0x1CE)
         *
         * Referenced by SPCR/DBG2 via the namespace name \_SB.UART.
         * ------------------------------------------------------------------
         */
        Device (UART)
        {
            Name (_HID, "QCOM1A16")
            Name (_UID, 0x0F)
            Name (_CCA, Zero)
            Name (_STR, Unicode ("QUP_2_SE_7,4W,DEBUG_UART"))

            Method (_CRS, 0, NotSerialized)
            {
                Name (RBUF, ResourceTemplate ()
                {
                    Memory32Fixed (ReadWrite, 0x0089C000, 0x00004000)
                    Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive) { 0x000001CE }
                })
                Return (RBUF)
            }

            Method (_STA, 0, NotSerialized) { Return (0x0B) }
        }
            /* ============ ported from Lenovo TB321FU (SM8650) ============ */
        Name (PSUB, "PKG110")
        Name (Q2ST, 0x0F)      /* stub from reference \_SB.Q2ST */
        Name (P0QP, 0x0F)      /* stub from reference \_SB.P0QP */
        /* ---------------- SPMI ---------------- */
Device (SPMI)
        {
            Name (_HID, "QCOM8058")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 SPMI PMIC arbiter")  // _DDN: DOS Device Name
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x0C400000,         // Address Base
                    0x00003000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x0C500000,         // Address Base
                    0x00400000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x0C440000,         // Address Base
                    0x00080000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x0C4C0000,         // Address Base
                    0x00020000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x0C42D000,         // Address Base
                    0x00004000,         // Address Length
                    )
            })
        }
        /* ---------------- PDC0 ---------------- */
Device (PDC0)
        {
            Name (_HID, "QCOM806C")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 power domain interrupt routing")  // _DDN: DOS Device Name
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x0B220000,         // Address Base
                    0x00030000,         // Address Length
                    )
            })
        }
        /* ---------------- PMB1 ---------------- */
Device (PMB1)
            {
                Name (_HID, "QCOM8061")  // _HID: Hardware ID
                Name (_UID, One)  // _UID: Unique ID
                Name (_DDN, "PM8550")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, One)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- PMK0 ---------------- */
Device (PMK0)
            {
                Name (_HID, "QCOM8060")  // _HID: Hardware ID
                Name (_UID, Zero)  // _UID: Unique ID
                Name (_DDN, "PMK8550")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, Zero)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }

                Device (SDM2)
                {
                    Name (_HID, "QCOM805A")  // _HID: Hardware ID
                    Name (_UID, Zero)  // _UID: Unique ID
                    Name (_DDN, "PMK8550 SDAM2")  // _DDN: DOS Device Name
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- PM01 ---------------- */
Device (PM01)
        {
            Name (_HID, "QCOM8069")  // _HID: Hardware ID
            Name (_UID, 0x0100)  // _UID: Unique ID
            Method (PDRQ, 0, NotSerialized)
            {
                Return (One)
            }

            Name (_DDN, "SM8650 PMIC interrupt controller")  // _DDN: DOS Device Name
            Name (_DEP, Package (0x03)  // _DEP: Dependencies
            {
                SPMI, 
                PDC0, 
                \_SB.PMB1.GPIO
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000201,
                }
                GpioIo (Exclusive, PullUp, 0x0000, 0x0000, IoRestrictionInputOnly,
                    "\\_SB.PMB1.GPIO", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x0005
                    }
            })
        }
        /* ---------------- VSC2 ---------------- */
Device (VSC2)
            {
                Name (_HID, "QCOM8062")  // _HID: Hardware ID
                Name (_UID, 0x02)  // _UID: Unique ID
                Name (_DDN, "PM8550VS-C")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x02)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- VSD3 ---------------- */
Device (VSD3)
            {
                Name (_HID, "QCOM8062")  // _HID: Hardware ID
                Name (_UID, 0x03)  // _UID: Unique ID
                Name (_DDN, "PM8550VS-D")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x03)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- VSE4 ---------------- */
Device (VSE4)
            {
                Name (_HID, "QCOM8062")  // _HID: Hardware ID
                Name (_UID, 0x04)  // _UID: Unique ID
                Name (_DDN, "PM8550VS-E")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x04)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- VSG6 ---------------- */
Device (VSG6)
            {
                Name (_HID, "QCOM8062")  // _HID: Hardware ID
                Name (_UID, 0x06)  // _UID: Unique ID
                Name (_DDN, "PM8550VS-G")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x06)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- PMB7 ---------------- */
Device (PMB7)
            {
                Name (_HID, "QCOM8063")  // _HID: Hardware ID
                Name (_UID, 0x07)  // _UID: Unique ID
                Name (_DDN, "PM8550B")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x07)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- PVE8 ---------------- */
Device (PVE8)
            {
                Name (_HID, "QCOM8064")  // _HID: Hardware ID
                Name (_UID, 0x08)  // _UID: Unique ID
                Name (_DDN, "PM8550VE")  // _DDN: DOS Device Name
                Device (GPIO)
                {
                    Name (_HID, "QCOM8065")  // _HID: Hardware ID
                    Name (_UID, 0x08)  // _UID: Unique ID
                    Name (_DEP, Package (0x01)  // _DEP: Dependencies
                    {
                        SPMI
                    })
                }
            }
        /* ---------------- AOSS ---------------- */
Device (AOSS)
        {
            Name (_HID, "QCOM8068")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 AOSS QMP mailbox")  // _DDN: DOS Device Name
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                IPCC
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x0C300000,         // Address Base
                    0x00000400,         // Address Length
                    )
            })
        }
        /* ---------------- RSTS ---------------- */
Device (RSTS)
        {
            Name (_HID, "QCOM806B")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 RPMh sleep statistics")  // _DDN: DOS Device Name
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                AOSS
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadOnly,
                    0x0C3F0000,         // Address Base
                    0x00000400,         // Address Length
                    )
            })
        }
        /* ---------------- GLNK ---------------- */
Device (GLNK)
        {
            Name (_HID, "QCOM8067")  // _HID: Hardware ID
            Name (_UID, 0x02)  // _UID: Unique ID
            Name (_DDN, "SM8650 ADSP GLINK")  // _DDN: DOS Device Name
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                IPCC
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x81D00000,         // Address Base
                    0x00200000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x01F43000,         // Address Base
                    0x00000004,         // Address Length
                    )
            })
        }
        /* ---------------- SMP2 ---------------- */
Device (SMP2)
        {
            Name (_HID, "QCOM806A")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 ADSP and CDSP SMP2P")  // _DDN: DOS Device Name
            Name (_DEP, Package (0x02)  // _DEP: Dependencies
            {
                GLNK, 
                IPCC
            })
        }
        /* ---------------- IPCC ---------------- */
Device (IPCC)
        {
            Name (_HID, "QCOM8066")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 APPS inter-processor communication controller")  // _DDN: DOS Device Name
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x00406000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000105,
                }
            })
        }
        /* ---------------- TREE ---------------- */
Device (TREE)
        {
            Name (_HID, "QCOM806F")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Alias (PSUB, _SUB)
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x82600000,         // Address Base
                    0x00100000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Edge, ActiveHigh, Exclusive, ,, )
                {
                    0x000003C2,
                }
            })
        }
        /* ---------------- CLKC ---------------- */
Device (CLKC)
        {
            Name (_HID, "QCOM8050")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DDN, "SM8650 clocks and RPMh resources")  // _DDN: DOS Device Name
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x00100000,         // Address Base
                    0x001F4200,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x17A20000,         // Address Base
                    0x00010000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000025,
                }
                Memory32Fixed (ReadOnly,
                    0x81C60000,         // Address Base
                    0x00020000,         // Address Length
                    )
            })
        }
        /* ---------------- PEP0 ---------------- */
Device (PEP0)
        {
            Name (_HID, "QCOM8051")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                CLKC
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x17D91000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x17D92000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x17D93000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x17D94000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x17D90000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x0000003E,
                }
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x0000003F,
                }
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000033,
                }
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000302,
                }
            })
        }
        /* ---------------- TSEM ---------------- */
Device (TSEM)
        {
            Name (_HID, "QCOM8059")  // _HID: Hardware ID
            Name (_CID, EisaId ("PNP0C02") /* PNP Motherboard Resources */)  // _CID: Compatible ID
            Name (_STA, 0x0F)  // _STA: Status
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadOnly,
                    0x0C228000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x0C229000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x0C22A000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x0C222000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x0C223000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x0C224000,         // Address Base
                    0x00001000,         // Address Length
                    )
            })
            OperationRegion (SR0R, SystemMemory, 0x0C222000, 0x1000)
            Field (SR0R, DWordAcc, NoLock, Preserve)
            {
                Offset (0x04), 
                CT0L,   32
            }

            OperationRegion (SR1R, SystemMemory, 0x0C223000, 0x1000)
            Field (SR1R, DWordAcc, NoLock, Preserve)
            {
                Offset (0x04), 
                CT1L,   32
            }

            OperationRegion (SR2R, SystemMemory, 0x0C224000, 0x1000)
            Field (SR2R, DWordAcc, NoLock, Preserve)
            {
                Offset (0x04), 
                CT2L,   32
            }

            OperationRegion (TM0R, SystemMemory, 0x0C228000, 0x1000)
            Field (TM0R, DWordAcc, NoLock, Preserve)
            {
                Offset (0xA0), 
                S000,   32, 
                S001,   32, 
                S002,   32, 
                S003,   32, 
                S004,   32, 
                S005,   32, 
                S006,   32, 
                S007,   32, 
                S008,   32, 
                S009,   32, 
                S00A,   32, 
                S00B,   32, 
                S00C,   32, 
                S00D,   32, 
                S00E,   32
            }

            OperationRegion (TM1R, SystemMemory, 0x0C229000, 0x1000)
            Field (TM1R, DWordAcc, NoLock, Preserve)
            {
                Offset (0xA0), 
                S100,   32, 
                S101,   32, 
                S102,   32, 
                S103,   32, 
                S104,   32, 
                S105,   32, 
                Offset (0xD4), 
                S10D,   32
            }

            OperationRegion (TM2R, SystemMemory, 0x0C22A000, 0x1000)
            Field (TM2R, DWordAcc, NoLock, Preserve)
            {
                Offset (0xA0), 
                S200,   32
            }

            Method (TEMP, 3, NotSerialized)
            {
                If ((((Arg0 & 0x00200003) != 0x00200001) || ((Arg0 & 
                    (One << (Arg1 + 0x03))) == Zero)))
                {
                    Return (0xFFFFFFFF)
                }

                Local0 = Timer
                Local1 = DerefOf (Arg2)
                While (((Local1 & 0x00200000) == Zero))
                {
                    If (((Timer - Local0) >= 0x00030D40))
                    {
                        Return (0xFFFFFFFF)
                    }

                    Sleep (One)
                    Local1 = DerefOf (Arg2)
                }

                Local1 &= 0x0FFF
                If ((Local1 & 0x0800))
                {
                    Return (((Local1 + 0x0AAC) - 0x1000))
                }

                Return ((Local1 + 0x0AAC))
            }
        }
        /* ---------------- BTNS ---------------- */
Device (BTNS)
        {
            Name (_HID, "ACPI0011" /* Generic Buttons Device */)  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Alias (PSUB, _SUB)
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                PM01
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                GpioInt (Edge, ActiveBoth, Exclusive, PullDown, 0x0000,
                    "\\_SB.PM01", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x003E
                    }
                GpioInt (Edge, ActiveBoth, Exclusive, PullUp, 0x05DC,
                    "\\_SB.PM01", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x000B
                    }
                GpioInt (Edge, ActiveBoth, Exclusive, PullDown, 0x0000,
                    "\\_SB.PM01", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x003F
                    }
            })
            Name (_DSD, Package (0x02)  // _DSD: Device-Specific Data
            {
                ToUUID ("fa6bd625-9ce8-470d-a2c7-b3ca36c4282e") /* Generic Buttons Device */, 
                Package (0x04)
                {
                    Package (0x05)
                    {
                        Zero, 
                        One, 
                        Zero, 
                        One, 
                        0x0D
                    }, 

                    Package (0x05)
                    {
                        One, 
                        Zero, 
                        One, 
                        One, 
                        0x81
                    }, 

                    Package (0x05)
                    {
                        One, 
                        One, 
                        One, 
                        0x0C, 
                        0xE9
                    }, 

                    Package (0x05)
                    {
                        One, 
                        0x02, 
                        One, 
                        0x0C, 
                        0xEA
                    }
                }
            })
        }
        /* ---------------- RP00 ---------------- */
Device (RP00)
            {
                Name (_ADR, Zero)  // _ADR: Address
            }
        /* ---------------- QPPX ---------------- */
Device (QPPX)
        {
            Name (_HID, "QCOM806D")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Alias (PSUB, _SUB)
            Name (_CCA, One)  // _CCA: Cache Coherency Attribute
            Name (RDY0, Zero)
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                Return (P0QP) /* \_SB_.P0QP */
            }

            Name (_DEP, Package (0x03)  // _DEP: Dependencies
            {
                CLKC, 
                GIO0, 
                AOSS
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x01C00000,         // Address Base
                    0x00003000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x01C06000,         // Address Base
                    0x00002000,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x60000000,         // Address Base
                    0x00000F1D,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x60000F20,         // Address Base
                    0x000000A8,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x60001000,         // Address Base
                    0x00001000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x60100000,         // Address Base
                    0x00000010,         // Address Length
                    )
                Memory32Fixed (ReadWrite,
                    0x01FF1100,         // Address Base
                    0x00000004,         // Address Length
                    )
                GpioIo (Exclusive, PullDown, 0x0000, 0x0000, IoRestrictionOutputOnly,
                    "\\_SB.GIO0", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x005E
                    }
                GpioIo (Exclusive, PullUp, 0x0000, 0x0640, IoRestrictionOutputOnly,
                    "\\_SB.GIO0", 0x00, ResourceConsumer, ,
                    )
                    {   // Pin list
                        0x0010
                    }
                PinFunction (Exclusive, PullUp, 0x0001, "\\_SB.GIO0", 0x00,
                    ResourceConsumer, ,)
                    {   // Pin list
                        0x005F
                    }
            })
            OperationRegion (GCVO, SystemMemory, 0x00152000, 0x0C)
            Field (GCVO, DWordAcc, NoLock, Preserve)
            {
                VOT0,   32, 
                Offset (0x08), 
                VOT8,   32
            }

            OperationRegion (GCPW, SystemMemory, 0x0016B008, 0x1000)
            Field (GCPW, DWordAcc, NoLock, Preserve)
            {
                PWR0,   32, 
                Offset (0xFFC), 
                PHY0,   32
            }

            Method (QCHK, 0, Serialized)
            {
                Local0 = Zero
                If (\_SB.PCI0.MCOK ())
                {
                    Local0 |= One
                }

                Local1 = PWR0 /* \_SB_.QPPX.PWR0 */
                Local2 = PHY0 /* \_SB_.QPPX.PHY0 */
                If ((((Local1 != 0xFFFFFFFF) && (Local2 != 0xFFFFFFFF)) && (
                    (Local1 & Local2) & 0x00010000)))
                {
                    Local0 |= 0x02
                }

                Local1 = VOT8 /* \_SB_.QPPX.VOT8 */
                Local2 = VOT0 /* \_SB_.QPPX.VOT0 */
                If (((((Local1 != 0xFFFFFFFF) && (Local2 != 0xFFFFFFFF)) && 
                    ((Local1 & 0x7F) == 0x7F)) && ((Local2 & 0x00081000) == 0x00081000)))
                {
                    Local0 |= 0x04
                }

                Return (Local0)
            }

            Method (PONL, 0, Serialized)
            {
                If (!RDY0)
                {
                    RDY0 = One
                    Notify (_SB, Zero) // Bus Check
                }

                Return (One)
            }

            Method (POFF, 0, Serialized)
            {
                If (RDY0)
                {
                    RDY0 = Zero
                    Notify (_SB, Zero) // Bus Check
                }

                Return (Zero)
            }
        }
        /* ---------------- QSMU ---------------- */
Device (QSMU)
        {
            Name (_HID, "QCOM80F2")  // _HID: Hardware ID
            Name (_UID, Zero)  // _UID: Unique ID
            Name (_CCA, One)  // _CCA: Cache Coherency Attribute
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x15000000,         // Address Base
                    0x00100000,         // Address Length
                    )
            })
            Name (SMAP, Package (0x02)
            {
                0x02, 
                Package (0x11)
                {
                    Package (0x03)
                    {
                        0x02, 
                        Zero, 
                        Package (0x02)
                        {
                            Package (0x04)
                            {
                                Zero, 
                                Zero, 
                                0x1400, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0100, 
                                Zero, 
                                0x1401, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        0x02, 
                        One, 
                        Package (0x06)
                        {
                            Package (0x04)
                            {
                                0x87030100, 
                                One, 
                                0x1C80, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x87030102, 
                                0x03, 
                                0x1C84, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x87030106, 
                                0x07, 
                                0x1C88, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x87030110, 
                                0x0F, 
                                0x1C90, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x87030120, 
                                0x1F, 
                                0x1CA0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x87030150, 
                                0x3F, 
                                0x1CC0, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.GPU0", 
                        Package (0x20)
                        {
                            Package (0x04)
                            {
                                0x01030000, 
                                Zero, 
                                0x1C00, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030001, 
                                Zero, 
                                0x1C02, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x00030000, 
                                Zero, 
                                0x0900, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x00030001, 
                                Zero, 
                                0x0902, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x00030002, 
                                Zero, 
                                0x0D00, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x00030003, 
                                Zero, 
                                0x0D02, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x000A0000, 
                                Zero, 
                                0x0901, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x000A0001, 
                                Zero, 
                                0x0D01, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x06030000, 
                                Zero, 
                                0x29DC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x06030001, 
                                Zero, 
                                0x2DDC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x06030002, 
                                Zero, 
                                0x29FC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x06030003, 
                                Zero, 
                                0x2DFC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x060A0000, 
                                Zero, 
                                0x29DD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x060A0001, 
                                Zero, 
                                0x2DDD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x060A0002, 
                                Zero, 
                                0x29FD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x060A0003, 
                                Zero, 
                                0x2DFD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C030000, 
                                One, 
                                0x04E6, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C030002, 
                                Zero, 
                                0x04F2, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C030003, 
                                One, 
                                0x04F6, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C030005, 
                                One, 
                                0x04F8, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C030007, 
                                Zero, 
                                0x04FF, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C090000, 
                                Zero, 
                                0x04F3, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C090001, 
                                One, 
                                0x04FC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0C090003, 
                                Zero, 
                                0x04FE, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x04030000, 
                                Zero, 
                                0x2180, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x04030001, 
                                Zero, 
                                0x21A0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x04030002, 
                                Zero, 
                                0x2187, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x04090000, 
                                Zero, 
                                0x2181, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x04090001, 
                                Zero, 
                                0x2185, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x040A0000, 
                                Zero, 
                                0x2183, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x040B0000, 
                                Zero, 
                                0x2184, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x040B0001, 
                                Zero, 
                                0x21A4, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.JPGE", 
                        Package (0x02)
                        {
                            Package (0x04)
                            {
                                0x02030000, 
                                Zero, 
                                0x20C0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x02030001, 
                                Zero, 
                                0x20E0, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.ARPC", 
                        Package (0x39)
                        {
                            Package (0x04)
                            {
                                0x17030034, 
                                Zero, 
                                0x1803, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030035, 
                                Zero, 
                                0x1804, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030036, 
                                Zero, 
                                0x1805, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030037, 
                                Zero, 
                                0x1806, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030038, 
                                Zero, 
                                0x1807, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030000, 
                                Zero, 
                                0x1181, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030001, 
                                Zero, 
                                0x11A1, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030002, 
                                Zero, 
                                0x1581, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030003, 
                                Zero, 
                                0x15A1, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030004, 
                                Zero, 
                                0x1182, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030005, 
                                Zero, 
                                0x11A2, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030006, 
                                Zero, 
                                0x1582, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030007, 
                                Zero, 
                                0x15A2, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030008, 
                                Zero, 
                                0x1183, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030009, 
                                Zero, 
                                0x11A3, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000A, 
                                Zero, 
                                0x1583, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000B, 
                                Zero, 
                                0x15A3, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000C, 
                                Zero, 
                                0x1184, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000D, 
                                Zero, 
                                0x11A4, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000E, 
                                Zero, 
                                0x1584, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703000F, 
                                Zero, 
                                0x15A4, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030010, 
                                Zero, 
                                0x1185, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030011, 
                                Zero, 
                                0x11A5, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030012, 
                                Zero, 
                                0x1585, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030013, 
                                Zero, 
                                0x15A5, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030014, 
                                Zero, 
                                0x1186, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030015, 
                                Zero, 
                                0x11A6, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030016, 
                                Zero, 
                                0x1586, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030017, 
                                Zero, 
                                0x15A6, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030018, 
                                Zero, 
                                0x1187, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030019, 
                                Zero, 
                                0x11A7, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001A, 
                                Zero, 
                                0x1587, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001B, 
                                Zero, 
                                0x15A7, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001C, 
                                Zero, 
                                0x1188, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001D, 
                                Zero, 
                                0x11A8, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001E, 
                                Zero, 
                                0x1588, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703001F, 
                                Zero, 
                                0x15A8, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030020, 
                                Zero, 
                                0x118B, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030021, 
                                Zero, 
                                0x11AB, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030022, 
                                Zero, 
                                0x158B, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030023, 
                                Zero, 
                                0x15AB, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030024, 
                                Zero, 
                                0x118C, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030025, 
                                Zero, 
                                0x11AC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030026, 
                                Zero, 
                                0x158C, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030027, 
                                Zero, 
                                0x15AC, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030028, 
                                Zero, 
                                0x118D, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030029, 
                                Zero, 
                                0x11AD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002A, 
                                Zero, 
                                0x158D, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002B, 
                                Zero, 
                                0x15AD, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002C, 
                                Zero, 
                                0x118E, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002D, 
                                Zero, 
                                0x11AE, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002E, 
                                Zero, 
                                0x158E, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x1703002F, 
                                Zero, 
                                0x15AE, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030030, 
                                Zero, 
                                0x118F, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030031, 
                                Zero, 
                                0x11AF, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030032, 
                                Zero, 
                                0x158F, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x17030033, 
                                Zero, 
                                0x15AF, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.IPA", 
                        Package (0x05)
                        {
                            Package (0x04)
                            {
                                0x0B030000, 
                                Zero, 
                                0x0480, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0B030001, 
                                Zero, 
                                0x0481, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0B030002, 
                                Zero, 
                                0x0482, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0B030003, 
                                Zero, 
                                0x0483, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0B030004, 
                                Zero, 
                                0x0484, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.USBA", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x07030002, 
                                Zero, 
                                0x180F, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.QDSS", 
                        Package (0x02)
                        {
                            Package (0x04)
                            {
                                0x19030000, 
                                Zero, 
                                0x04A0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x19030001, 
                                Zero, 
                                0x04C0, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.ADSP.ADCM", 
                        Package (0x04)
                        {
                            Package (0x04)
                            {
                                0x07030000, 
                                Zero, 
                                0x1801, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x07030020, 
                                Zero, 
                                0x1061, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x07030021, 
                                Zero, 
                                0x1001, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x07030022, 
                                Zero, 
                                0x1081, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.SDC1", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x88030000, 
                                Zero, 
                                0x0C00, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.SDC2", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x86030000, 
                                Zero, 
                                0x0540, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.UFS0", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x81030000, 
                                Zero, 
                                0x60, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.URS0", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x80030000, 
                                Zero, 
                                0xE0, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.URS1", 
                        Package (0x01)
                        {
                            Package (0x04)
                            {
                                0x80030001, 
                                Zero, 
                                0xA0, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.GPU0.AVS0", 
                        Package (0x19)
                        {
                            Package (0x04)
                            {
                                0x01030000, 
                                Zero, 
                                0x2000, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030001, 
                                Zero, 
                                0x2020, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030002, 
                                Zero, 
                                0x2040, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030003, 
                                Zero, 
                                0x2062, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030004, 
                                Zero, 
                                0x0800, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030005, 
                                Zero, 
                                0x0820, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030006, 
                                Zero, 
                                0x0840, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030007, 
                                Zero, 
                                0x0860, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030008, 
                                Zero, 
                                0x0880, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030009, 
                                Zero, 
                                0x08A0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000A, 
                                Zero, 
                                0x08C0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000B, 
                                Zero, 
                                0x08E0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000C, 
                                Zero, 
                                0x0C00, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000D, 
                                Zero, 
                                0x0C20, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000E, 
                                Zero, 
                                0x0C40, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x0103000F, 
                                Zero, 
                                0x0C60, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030010, 
                                Zero, 
                                0x0C80, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030011, 
                                Zero, 
                                0x0CA0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030012, 
                                Zero, 
                                0x0CC0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030013, 
                                Zero, 
                                0x0CE0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030014, 
                                Zero, 
                                0x2080, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030015, 
                                Zero, 
                                0x20A0, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030016, 
                                Zero, 
                                0x2140, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030017, 
                                Zero, 
                                0x2100, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x01030018, 
                                Zero, 
                                0x2120, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.QGP1", 
                        Package (0x03)
                        {
                            Package (0x04)
                            {
                                0x03000001, 
                                Zero, 
                                0xB6, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x03000002, 
                                Zero, 
                                0xB8, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x03000004, 
                                Zero, 
                                0xA3, 
                                Zero
                            }
                        }
                    }, 

                    Package (0x03)
                    {
                        One, 
                        "\\_SB.QGP2", 
                        Package (0x03)
                        {
                            Package (0x04)
                            {
                                0x03000001, 
                                Zero, 
                                0x0436, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x03000002, 
                                Zero, 
                                0x0438, 
                                Zero
                            }, 

                            Package (0x04)
                            {
                                0x03000004, 
                                Zero, 
                                0x0423, 
                                Zero
                            }
                        }
                    }
                }
            })
        }
        /* ---------------- QGP1 ---------------- */
Device (QGP1)
        {
            Name (_HID, "QCOM8052")  // _HID: Hardware ID
            Name (_UID, One)  // _UID: Unique ID
            Name (_CCA, One)  // _CCA: Cache Coherency Attribute
            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                CLKC
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x00A00000,         // Address Base
                    0x00060000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x00AC0000,         // Address Base
                    0x00002000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x00000139,
                }
            })
        }
        /* ---------------- QGP2 ---------------- */
Device (QGP2)
        {
            Name (_HID, "QCOM8052")  // _HID: Hardware ID
            Name (_UID, 0x02)  // _UID: Unique ID
            Name (_CCA, One)  // _CCA: Cache Coherency Attribute
            Method (_STA, 0, NotSerialized)  // _STA: Status
            {
                Return (Q2ST) /* \_SB_.Q2ST */
            }

            Name (_DEP, Package (0x01)  // _DEP: Dependencies
            {
                CLKC
            })
            Name (_CRS, ResourceTemplate ()  // _CRS: Current Resource Settings
            {
                Memory32Fixed (ReadWrite,
                    0x00800000,         // Address Base
                    0x00060000,         // Address Length
                    )
                Memory32Fixed (ReadOnly,
                    0x008C0000,         // Address Base
                    0x00002000,         // Address Length
                    )
                Interrupt (ResourceConsumer, Level, ActiveHigh, Exclusive, ,, )
                {
                    0x0000026E,
                }
            })
        }
    }
}
