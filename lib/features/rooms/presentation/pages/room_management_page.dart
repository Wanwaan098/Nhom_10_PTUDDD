import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/room_model.dart';
import '../../data/datasources/room_remote_datasource.dart';
import '../../data/repositories/room_repository_impl.dart';
import '../../domain/entities/room_entity.dart';
import '../widgets/room_form.dart';
import 'package:ngoctran/core/presentation/widget/app_drawer.dart';

class RoomManagementPage extends StatefulWidget {
  const RoomManagementPage({super.key});

  @override
  State<RoomManagementPage> createState() => _RoomManagementPageState();
}

class _RoomManagementPageState extends State<RoomManagementPage> {
  late final RoomRepositoryImpl roomRepository;
  final TextEditingController searchController = TextEditingController();
  String selectedLoaiPhong = 'Tất cả';
  String selectedTinhTrang = 'Tất cả';
  final Color pastelPurple = const Color.fromARGB(255, 228, 185, 241);

  @override
  void initState() {
    super.initState();
    final remoteDataSource = RoomRemoteDataSource(FirebaseFirestore.instance);
    roomRepository = RoomRepositoryImpl(remoteDataSource);
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F4FB),
      appBar: AppBar(
        title: const Text('Quản lý phòng'),
        backgroundColor: pastelPurple,
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(110),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                _buildSearchField(),
                const SizedBox(height: 8),
                _buildFilters(),
              ],
            ),
          ),
        ),
      ),
      drawer: AppDrawer(user: user),
      floatingActionButton: _buildAddButton(),
      body: _buildRoomList(),
    );
  }

  Widget _buildSearchField() => TextField(
        controller: searchController,
        decoration: InputDecoration(
          prefixIcon: Icon(Icons.search, color: pastelPurple),
          hintText: 'Tìm theo số phòng...',
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
        ),
        onChanged: (_) => setState(() {}),
      );

  Widget _buildFilters() => Row(
        children: [
          Expanded(
            child: _buildDropdown(
              label: 'Loại phòng',
              value: selectedLoaiPhong,
              options: ['Tất cả', 'Standard', 'Deluxe', 'Suite', 'Presidential'],
              onChanged: (val) => setState(() => selectedLoaiPhong = val!),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _buildDropdown(
              label: 'Tình trạng',
              value: selectedTinhTrang,
              options: ['Tất cả', 'Trống', 'Đã đặt'],
              onChanged: (val) => setState(() => selectedTinhTrang = val!),
            ),
          ),
        ],
      );

  Widget _buildDropdown({
    required String label,
    required String value,
    required List<String> options,
    required void Function(String?) onChanged,
  }) =>
      DropdownButtonFormField<String>(
        initialValue: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: pastelPurple),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        ),
        dropdownColor: Colors.white,
        items: options.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
        onChanged: onChanged,
      );

  Widget _buildAddButton() => FloatingActionButton.extended(
        backgroundColor: pastelPurple,
        onPressed: () => showDialog(
          context: context,
          builder: (_) => RoomForm(onSubmit: (room) async {
            await roomRepository.addRoom(Room(
              id: '',
              soPhong: room.soPhong,
              tang: room.tang,
              loaiPhong: room.loaiPhong,
              giaDem: room.giaDem,
              tinhTrang: room.tinhTrang,
              anhPhong: room.anhPhong,
              moTa: room.moTa,
            ));
          }),
        ),
        label: const Text('Thêm phòng mới'),
        icon: const Icon(Icons.add),
      );

  Widget _buildRoomList() => SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: StreamBuilder<List<Room>>(
          stream: roomRepository.getRoomsStream(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const Center(child: Text('Chưa có phòng nào.'));
            }

            final rooms = snapshot.data!;
            final filteredRooms = rooms.where((r) {
              final searchMatch = r.soPhong.contains(searchController.text.trim());
              final typeMatch = selectedLoaiPhong == 'Tất cả' || r.loaiPhong == selectedLoaiPhong;
              final statusMatch = selectedTinhTrang == 'Tất cả' || r.tinhTrang == selectedTinhTrang;
              return searchMatch && typeMatch && statusMatch;
            }).toList();

            final total = rooms.length;
            final emptyRooms = rooms.where((r) => r.tinhTrang == 'Trống').length;
            final bookedRooms = rooms.where((r) => r.tinhTrang == 'Đã đặt').length;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildStatsRow(total, emptyRooms, bookedRooms),
                const SizedBox(height: 20),
                ...filteredRooms.map(_buildRoomCard),
              ],
            );
          },
        ),
      );

  Widget _buildStatsRow(int total, int empty, int booked) => Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatCard('Tổng số phòng', '$total', Icons.hotel, Colors.blue),
          _buildStatCard('Phòng trống', '$empty', Icons.meeting_room, Colors.green),
          _buildStatCard('Đã đặt', '$booked', Icons.event_busy, Colors.orange),
        ],
      );

  Widget _buildStatCard(String label, String value, IconData icon, Color color) => Container(
        width: 200,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 30),
            const SizedBox(height: 6),
            Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            Text(label, style: const TextStyle(fontSize: 13, color: Colors.black54)),
          ],
        ),
      );

  Widget _buildRoomCard(Room r) => Card(
        color: Colors.white,
        margin: const EdgeInsets.symmetric(vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(r.anhPhong, width: 130, height: 100, fit: BoxFit.cover),
              ),
              const SizedBox(width: 16),
              Expanded(child: _buildRoomInfo(r)),
              _buildRoomActions(r),
            ],
          ),
        ),
      );

  Widget _buildRoomInfo(Room r) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Phòng ${r.soPhong} - ${r.loaiPhong}',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: pastelPurple)),
          const SizedBox(height: 4),
          Text('Giá: ${r.giaDem} VNĐ/đêm'),
          Text('Tầng: ${r.tang}'),
          Text(
            'Trạng thái: ${r.tinhTrang}',
            style: TextStyle(
              color: r.tinhTrang == 'Trống'
                  ? Colors.green
                  : r.tinhTrang == 'Đã đặt'
                      ? Colors.red
                      : Colors.black,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );

  Widget _buildRoomActions(Room r) => Column(
        children: [
          IconButton(
            icon: Icon(Icons.edit, color: pastelPurple),
            onPressed: () => showDialog(
              context: context,
              builder: (_) => RoomForm(
                room: RoomModel(
                  id: r.id,
                  soPhong: r.soPhong,
                  tang: r.tang,
                  loaiPhong: r.loaiPhong,
                  giaDem: r.giaDem,
                  tinhTrang: r.tinhTrang,
                  anhPhong: r.anhPhong,
                  moTa: r.moTa,
                ),// truyền dữ liệu phòng hiện tại
                onSubmit: (updatedRoom) async {
                  await roomRepository.updateRoom(Room(
                    id: r.id,
                    soPhong: updatedRoom.soPhong,
                    tang: updatedRoom.tang,
                    loaiPhong: updatedRoom.loaiPhong,
                    giaDem: updatedRoom.giaDem,
                    tinhTrang: updatedRoom.tinhTrang,
                    anhPhong: updatedRoom.anhPhong,
                    moTa: updatedRoom.moTa,
                  ));
                },
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete, color: Color.fromARGB(255, 228, 90, 80)),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Xác nhận xóa'),
                  content: Text('Bạn có chắc muốn xóa phòng ${r.soPhong}?'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Hủy')),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Xóa'),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await roomRepository.deleteRoom(r.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text('Đã xóa phòng ${r.soPhong}'),
                    backgroundColor: Colors.redAccent,
                  ));
                }
              }
            },
          ),
        ],
      );
}
