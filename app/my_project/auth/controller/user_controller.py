from flask import jsonify, request

class UserController:
    def __init__(self, service):
        self.service = service

    def get_all(self):
        return jsonify(self.service.get_all()), 200

    def get_by_id(self, user_id):
        user = self.service.get_by_id(user_id)
        if user:
            return jsonify(user), 200
        return jsonify({"message": "Користувача не знайдено"}), 404

    def create(self, data):
        if not all(k in data for k in ("username", "email", "password_hash")):
            return jsonify({"message": "Відсутні обов'язкові поля"}), 400
        
        user_id = self.service.create(data)
        return jsonify({"id": user_id, "message": "Користувача створено"}), 201

    def update(self, user_id, data):
        if not all(k in data for k in ("username", "email")):
            return jsonify({"message": "Відсутні поля для оновлення"}), 400

        updated_rows = self.service.update(user_id, data)
        if updated_rows > 0:
            return jsonify({"message": "Дані користувача оновлено"}), 200
        return jsonify({"message": "Користувача не знайдено або дані ідентичні"}), 404

    def delete(self, user_id):
        deleted_rows = self.service.delete(user_id)
        if deleted_rows > 0:
            return jsonify({"message": "Користувача видалено"}), 200
        return jsonify({"message": "Користувача не знайдено"}), 404
    
    def insert_10_nonames(self):
        try:
            self.service.insert_10_nonames()
            return jsonify({"message": "10 користувачів (Noname) успішно додано до бази!"}), 201
        except Exception as e:
            return jsonify({"error": str(e)}), 500

    def run_cursor_split(self):
        try:
            self.service.run_cursor_split()
            return jsonify({"message": "Курсор успішно відпрацював! Перевір нові таблиці в базі даних."}), 200
        except Exception as e:
            return jsonify({"error": str(e)}), 500
        
    def get_users_log(self):
        try:
            logs = self.service.get_users_log()
            return jsonify(logs), 200
        except Exception as e:
            return jsonify({"error": str(e)}), 500

    # --- методи ---
    def insert_user_stat(self):
        data = request.get_json()
        try:
            self.service.insert_user_stat(data['user_id'], data['matches'], data['points'])
            return jsonify({"message": "Статистику успішно додано!"}), 201
        except Exception as e:
            return jsonify({"detail": str(e)}), 404

    def insert_server_member_by_name(self):
        data = request.get_json()
        try:
            self.service.insert_server_member_by_name(data['username'], data['server_name'])
            return jsonify({"message": "Гравця успішно додано на сервер!"}), 201
        except Exception as e:
            return jsonify({"detail": str(e)}), 400

    def show_max_points(self):
        try:
            val = self.service.show_max_points()
            return jsonify({"max_points": val}), 200
        except Exception as e:
            return jsonify({"detail": str(e)}), 500

    def test_prevent_member_delete(self):
        try:
            self.service.test_prevent_member_delete()
            return jsonify({"message": "Запис видалено"}), 200
        except Exception as e:
            return jsonify({"detail": str(e)}), 400