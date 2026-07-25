`include "common_tasks.vh"

reg [31:0] test_phase;
reg [31:0] test_phase_d;
integer i,j;
integer err_cnt;
integer timeout;
integer timeout_d;

reg [31:0] exp_data [0:63];
reg [31:0] rx_data;
reg [31:0] p_csr_h;
reg [31:0] p_csr_d;
reg [1:0] dmac_h_resp;
reg [1:0] dmac_d_resp;
reg [31:0] src_data;
reg [31:0] dst_data;

//DMA, Descriptor start address
localparam pRD_DMA_ST_ADDR = 32'h0_0000;
localparam pWR_DMA_ST_ADDR = 32'h1_0000;
localparam pRD_DSC_ST_ADDR = 32'h3_0000;
localparam pWR_DSC_ST_ADDR = 32'h3_4000;


initial begin
	$display("");
	$display("========================================");
	$display("TEST START");
	$display("========================================");
	test_phase = 0;

	err_cnt = 0;
	timeout = 0;

	set_force_r_err(0);

	@(posedge ctrl_reset_n_h);
	idle_h(20);

	$display("[%0t] Status before setup", $time);
	read_link_regs();

	$display("[%0t] Setup SATA HOST", $time);
	setup_sata_host(32'h0000_0000);	//NCONF = 0x8000_0100

	idle_h(20);

	$display("[%0t] Setup SATA DEVICE", $time);
	setup_sata_device(32'h2000_0000);	//NCONF = 0xA000_0100 something wrong?

	$display("[%0t] Status after setup", $time);
	wait_init_linkup_ready(2000);

	$display("[INFO][%0t] Link up", $time);


	$display("========================================");
	$display("[INFO][%0t] Setup Host/Device AXI4 space for DMA", $time);
	$display("========================================");
	//AXI4 slave model timing set
	test_phase = 1;
//	axi4_read_slave_h.aval_del = 1;
//	axi4_read_slave_h.dval_del = 1;
//	axi4_read_slave_d.aval_del = 1;
//	axi4_read_slave_d.dval_del = 1;

	//Host descripter, data
	axi4_read_slave_h.init(1'b0, 256);	//init random, 256DW

	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+0] =	{
							5'h0, 	//ID(not AXI ID)
							17'h0, 	//R
							3'b111,	//AXI AxSIZE = 128beat
							2'h0,	//R
							1'b0, 	//EN_TDLAST
							1'b1, 	//EN_MDLAST
							1'b1,	//EN_EOF
							1'h1,	//EN_SOF
							1'b1	//LAST Descriptor
											};	//TD_CTRL
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+1] =	pRD_DMA_ST_ADDR+32'h0;	//TD_ADR
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+2] =	32'h000F_FFFF;			//TD_AMSK
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+3] =	32'd128;				//TD_CNT (128DW)
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+4] =	{
							5'h0, 	//ID(not AXI ID)
							17'h0, 	//R
							3'b111,	//AXI AxSIZE = 128beat
							2'h0,	//R
							1'b0, 	//EN_TDLAST
							1'b1, 	//EN_MDLAST
							1'b1,	//EN_EOF
							1'h1,	//EN_SOF
							1'b1	//LAST Descriptor
											};	//TD_CTRL
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+5] =	pRD_DMA_ST_ADDR+32'h200;	//TD_ADR
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+6] =	32'h000F_FFFF;				//TD_AMSK
	axi4_read_slave_h.mem[(pRD_DSC_ST_ADDR/4)+7] =	32'd128;					//TD_CNT (128DW)

	//Device descripter, data
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+0] =	{
							5'h0, 	//ID(not AXI ID)
							17'h0, 	//R
							3'b111,	//AXI AxSIZE = 128beat
							2'h0,	//R
							1'b0, 	//EN_TDLAST
							1'b1, 	//EN_MDLAST
							1'b1,	//EN_EOF
							1'h1,	//EN_SOF
							1'b1	//LAST Descriptor
											};	//TD_CTRL
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+1] =	pWR_DMA_ST_ADDR+32'h0;	//TD_ADR
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+2] =	32'h000F_FFFF;			//TD_AMSK
	axi4_read_slave_h.mem[(pWR_DSC_ST_ADDR/4)+3] =	32'd128;				//TD_CNT (128DW)
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+4] =	{
							5'h0, 	//ID(not AXI ID)
							17'h0, 	//R
							3'b111,	//AXI AxSIZE = 128beat
							2'h0,	//R
							1'b0, 	//EN_TDLAST
							1'b1, 	//EN_MDLAST
							1'b1,	//EN_EOF
							1'h1,	//EN_SOF
							1'b1	//LAST Descriptor
											};	//TD_CTRL
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+5] =	pWR_DMA_ST_ADDR+32'h200;	//TD_ADR
	axi4_read_slave_d.mem[(pWR_DSC_ST_ADDR/4)+6] =	32'h000F_FFFF;				//TD_AMSK
	axi4_read_slave_h.mem[(pWR_DSC_ST_ADDR/4)+7] =	32'd128;					//TD_CNT (128DW)


	$display("========================================");
	$display("[INFO][%0t] Reg H2D FIS H->D", $time);
	$display("========================================");
	test_phase = 2;

	//Host Tx
	exp_data[0] = 32'h00_00_00_27;
	exp_data[1] = $random;
	exp_data[2] = $random;
	exp_data[3] = $random;
	exp_data[4] = $random;

	axl_write_h(`addrFIFO, 4'hF, exp_data[0]);
	axl_write_h(`addrFIFO, 4'hF, exp_data[1]);
	axl_write_h(`addrFIFO, 4'hF, exp_data[2]);
	axl_write_h(`addrFIFO, 4'hF, exp_data[3]);
	axl_write_h(`addrFIFO, 4'hF, exp_data[4]);
	axl_write_h(`addrNCTRL, 4'hF, 32'h0000_0003);	//non-repeatable, non-DMA Tx

	//Device Rx
	timeout = 0;
	d_nstat = 0;
	while (	!(d_nstat[7:0] == 8'b0000_0011) &&	//ROK+, NEW+
			(timeout < 1000)
	) begin
		axl_read_d(`addrNSTAT, d_nstat);
		idle_d(5);
		timeout = timeout + 1;
	end
	if (timeout >= 1000) begin
		$display("[FAIL] Timeout waiting for Device to receive");
		$display("[FAIL] Device NSTAT = %08x", d_nstat);
		$finish;
	end
	else	$display("[INFO] Device receive complete. NSTAT = %08x", d_nstat);

	//check received data on Device
	for (i = 0;i < 5;i = i+1) begin
		axl_read_d(`addrDMA, rx_data);
		if (rx_data !== exp_data[i]) begin
			$display("[FAIL] i=%0d exp=%08x got=%08x [%0t]", i, exp_data[i], rx_data, $time);
			err_cnt = err_cnt + 1;
		end
	end

	//clear status (INT)
	axl_write_d(`addrNSTAT, 4'hF, 32'h0000_00FF);
	axl_write_h(`addrNSTAT, 4'hF, 32'h0000_00FF);


	$display("========================================");
	$display("[INFO][%0t]", $time);
	$display("      DMA Active FIS D->H");
	$display("      Data FIS H->D");
	$display("========================================");

	for (j = 0;j < 1;j = j+1) begin	//sets
		fork
			begin	//Device
				//setup DMA
				test_phase_d = 32'h10;
				axl_dmac_d.write(32'h0000_0010, 4'hF, 32'h0000_0001);			//INE0 - in
				axl_dmac_d.write(32'h0000_0200, 4'hF, 32'h0000_FF01);			//(I)P_CSR - clear int, Enable
				axl_dmac_d.write(32'h0000_0204, 4'hF, pWR_DSC_ST_ADDR+j*16);	//(I)P_LP - pointer

				//Device Tx DMA Active FIS
				test_phase_d = 32'h11;
				exp_data[0] = 32'h00_00_00_39;
				axl_write_d(`addrFISDW0, 4'hF, exp_data[0]);
				axl_write_d(`addrNCTRL, 4'hF, 32'h0000_0013);	//1FIS, non-repeatable, non-DMA Tx

				axl_read_d(`addrNSTAT, d_nstat);
				timeout_d = 0;
				while (
					!((d_nstat[31:24] == 8'h39) &&		//FID type=DMA ACTIVE
					(d_nstat[7:0] == 8'b0010_0000)) &&	//TX_OK+
					(timeout_d < 1000)
				) begin
					axl_read_d(`addrNSTAT, d_nstat);
					idle_d(5);
					timeout_d = timeout_d + 1;
				end
				if (timeout_d >= 1000) begin
					$display("[FAIL] Timeout waiting for Device Tx");
					$display("[FAIL] Device NSTAT = %08x", d_nstat);
					$finish;
				end
				else	$display("[INFO] Device Tx complete. NSTAT = %08x", d_nstat);
				axl_write_d(`addrNSTAT, 4'hF, 32'h0000_00FF);	//Clear INT

				//Device Rx Data FIS
				test_phase_d = 32'h12;
				@(posedge ctrl_int_o_d);
				axl_read_d(`addrNSTAT, d_nstat); //might be NEW+
				axl_dmac_d.write(32'h0000_0004, 4'hF, 32'h0000_0001);	//DMA kick P_EN(G_CHEN) - in
				axl_write_d(`addrNCTRL, 4'hF, 32'h0000_0100);	//CNT=1
				timeout_d = 0;
				while (
					!((d_nstat[31:24] == 8'h46) &&		//FID type=Data
					(d_nstat[7:0] == 8'b0000_0011)) &&	//ROK+, NEW+
					(timeout < 1000)
				) begin
					axl_read_d(`addrNSTAT, d_nstat);
					timeout = timeout + 1;
				end
				if (timeout >= 1000) begin
					$display("[FAIL] Timeout waiting for Device Rx");
					$display("[FAIL] Device NSTAT = %08x", d_nstat);
					$finish;
				end
				else	$display("[INFO] Device Rx complete. NSTAT = %08x", d_nstat);
				axl_write_d(`addrNSTAT, 4'hF, 32'h0000_00FF);	//Clear INT
			end
			begin	//Host
				//setup DMA
				test_phase = 32'h10;
				axl_dmac_h.write(32'h0000_0010, 4'hF, 32'h0001_0000);			//INE0 - out
				axl_dmac_h.write(32'h0000_0400, 4'hF, 32'h0000_FF01);			//(O)P_CSR - clear int, Enable
				axl_dmac_h.write(32'h0000_0404, 4'hF, pRD_DSC_ST_ADDR+j*16);	//(O)P_LP - pointer

				//Host Rx DMA Active FIS->Tx Data FIS
				test_phase = 32'h11;
				axl_read_h(`addrNSTAT, h_nstat);
				timeout = 0;
				while (
					!((h_nstat[31:24] == 8'h39) &&		//FID type=DMA ACTIVE
					(h_nstat[7:0] == 8'b0000_0011)) &&	//ROK+, NEW+
					(timeout < 1000)
				) begin
					axl_read_h(`addrNSTAT, h_nstat);
					idle_h(5);
					timeout = timeout + 1;
				end
				if (timeout >= 1000) begin
					$display("[FAIL] Timeout waiting for Host Rx");
					$display("[FAIL] Host NSTAT = %08x", h_nstat);
					$finish;
				end
				else	$display("[INFO] Host Rx complete. NSTAT = %08x", h_nstat);
				axl_write_h(`addrNCTRL, 4'hF, 32'h0000_0008);	//Clear FIFO
				axl_write_h(`addrNSTAT, 4'hF, 32'h0000_00FF);	//Clear INT
				axl_write_h(`addrFISDW0, 4'hF, 32'h0000_0046);	//Data FIS
				axl_write_h(`addrNCTRL, 4'hF, 32'h0000_0012);	//non-repeatable, DMA Tx
				axl_dmac_h.write(32'h0000_0004, 4'hF, 32'h0001_0000);	//DMA kick P_EN(G_CHEN) - out

				//wait end
				test_phase = 32'h12;
				axl_read_h(`addrNSTAT, h_nstat);
				timeout = 0;
				while (
					!((h_nstat[31:24] == 8'h46) &&		//FID type=Data
					((h_nstat[7:0] == 8'b0001_0000) ||	//TXOK+
					(h_nstat[7:0] == 8'b0100_0000))) &&	//BU+
					(timeout < 1000)
				) begin
					axl_read_h(`addrNSTAT, h_nstat);
					idle_h(5);
					timeout = timeout + 1;
				end
				if (timeout >= 1000) begin
					$display("[FAIL] Timeout waiting for Host Tx");
					$display("[FAIL] Host NSTAT = %08x", h_nstat);
					$finish;
				end
				else	$display("[INFO] Host Tx complete. NSTAT = %08x", h_nstat);
				axl_write_h(`addrNSTAT, 4'hF, 32'h0000_00FF);	//Clear INT
			end
		join //Host,Device done

		//check Host DMA complete
		test_phase = 32'h13;
  		axl_dmac_h.read(32'h0000_0400);
		axl_dmac_h.get_data(p_csr_h, dmac_h_resp);
		timeout = 0;
		while (
			!(p_csr_h[15:12] == 4'b1101) && //I_ADONE+, I_LTD+, I_DONE+
			(timeout < 1000)
		) begin
	  		axl_dmac_h.read(32'h0000_0400);
			axl_dmac_h.get_data(p_csr_h, dmac_h_resp);
			idle_h(5);
			timeout = timeout + 1;
		end
		if (timeout >= 1000) begin
			$display("[FAIL] Timeout waiting for Host DMA complete");
			$display("[FAIL] Host P_CSR(O) = %08x", p_csr_h);
			$finish;
		end
		else	$display("[INFO] Host DMA complete. P_CSR(O) = %08x", p_csr_h);

		//check Device DMA complete
		test_phase = 32'h13;
  		axl_dmac_d.read(32'h0000_0400);
		axl_dmac_d.get_data(p_csr_d, dmac_d_resp);
		timeout = 0;
		while (
			!(p_csr_d[15:12] == 4'b1101) && //I_ADONE+, I_LTD+, I_DONE+
			(timeout < 1000)
		) begin
	  		axl_dmac_d.read(32'h0000_0400);
			axl_dmac_d.get_data(p_csr_d, dmac_d_resp);
			idle_d(5);
			timeout = timeout + 1;
		end
		if (timeout >= 1000) begin
			$display("[FAIL] Timeout waiting for Device DMA complete");
			$display("[FAIL] Device P_CSR(I) = %08x", p_csr_d);
			$finish;
		end
		else	$display("[INFO] Device DMA complete. P_CSR(I) = %08x", p_csr_d);

		//check Data
		test_phase = 32'h14;
		for (i = 0;i < 128;i = i + 1) begin
			src_data = axi4_read_slave_h.mem[(pRD_DMA_ST_ADDR/4+i+j*128)];
			dst_data = axi4_write_slave_d.mem[(pWR_DMA_ST_ADDR/4+i+j*128)];
			if (src_data !== dst_data) begin
				$display("[FAIL] DMA(%d) i=%0d src=%08x dst=%08x", j, i, src_data, dst_data);
				err_cnt = err_cnt + 1;
			end
		end
	end

	//clear status (INT)
	axl_write_d(`addrNSTAT, 4'hF, 32'h0000_00FF);	//clear int
	axl_write_h(`addrNSTAT, 4'hF, 32'h0000_00FF);	//clear int
	axl_dmac_h.write(32'h0000_0400, 4'hF, 32'h0000_FF01);	//(O)P_CSR - clear int, Enable
	axl_dmac_d.write(32'h0000_0200, 4'hF, 32'h0000_FF01);	//(I)P_CSR - clear int, Enable


	// Final result
	if (err_cnt == 0) begin
		$display("========================================");
		$display("[PASS] dma_write_test PASSED");
		$display("========================================");
	end
	else begin
		$display("========================================");
		$display("[FAIL] dma_write_test FAILED: err_cnt=%0d", err_cnt);
		$display("========================================");
	end

	#1000;
	$finish;
end
