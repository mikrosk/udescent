/* IPX stub: no network */

#include "types.h"
#include "ipx.h"

static ubyte ipx_address[10];

int ipx_init(int socket_number, int show_address)
{
	(void)socket_number; (void)show_address;
	return 3;		// no network
}

int ipx_change_default_socket(ushort socket_number)
{
	(void)socket_number;
	return -3;
}

ubyte *ipx_get_my_local_address()
{
	return ipx_address + 4;
}

ubyte *ipx_get_my_server_address()
{
	return ipx_address;
}

void ipx_get_local_target(ubyte *server, ubyte *node, ubyte *local_target)
{
	(void)server;
	memcpy(local_target, node, 6);
}

int ipx_get_packet_data(ubyte *data)
{
	(void)data;
	return 0;
}

void ipx_send_broadcast_packet_data(ubyte *data, int datasize)
{
	(void)data; (void)datasize;
}

void ipx_send_packet_data(ubyte *data, int datasize, ubyte *network, ubyte *address, ubyte *immediate_address)
{
	(void)data; (void)datasize; (void)network; (void)address; (void)immediate_address;
}

void ipx_send_internetwork_packet_data(ubyte *data, int datasize, ubyte *server, ubyte *address)
{
	(void)data; (void)datasize; (void)server; (void)address;
}

void ipx_read_user_file(char *filename)
{
	(void)filename;
}

void ipx_read_network_file(char *filename)
{
	(void)filename;
}
