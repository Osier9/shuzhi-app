import { pool } from '../config/database.js';

const USER_COLUMNS = '`id`, `username`, `password_hash`';

function toUser(row) {
  if (!row) {
    return null;
  }
  return {
    id: Number(row.id),
    username: row.username,
    passwordHash: row.password_hash,
  };
}

export async function findByUsername(username) {
  const [rows] = await pool.query(
    `SELECT ${USER_COLUMNS} FROM users WHERE username = ? LIMIT 1`,
    [username],
  );
  return toUser(rows[0]);
}

export async function findById(id) {
  const [rows] = await pool.query(
    `SELECT ${USER_COLUMNS} FROM users WHERE id = ? LIMIT 1`,
    [id],
  );
  return toUser(rows[0]);
}

export async function createUser(username, passwordHash) {
  const [result] = await pool.query(
    'INSERT INTO users (username, password_hash) VALUES (?, ?)',
    [username, passwordHash],
  );
  return { id: Number(result.insertId), username };
}

/**
 * 删除账号。users 的外键均为 ON DELETE CASCADE，
 * 因此该用户全部业务数据会在同一事务内一并删除。
 */
export async function deleteUser(id) {
  const connection = await pool.getConnection();
  try {
    await connection.beginTransaction();
    await connection.query('DELETE FROM users WHERE id = ?', [id]);
    await connection.commit();
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}
