<?php
error_reporting(E_ALL ^ E_DEPRECATED ^ E_WARNING);
header('Content-Type: application/json; charset=utf-8');
require_once __DIR__ . '/conn.php';
if (!isset($conn) || !($conn instanceof mysqli)) {
    echo json_encode(["success" => false, "message" => "数据库连接失败"]);
    exit();
}

// 接收参数
$username = isset($_POST['username']) ? htmlspecialchars($_POST['username']) : '';
$password = isset($_POST['password']) ? $_POST['password'] : '';
$password1 = isset($_POST['password1']) ? $_POST['password1'] : '';
$email = isset($_POST['email']) ? htmlspecialchars($_POST['email']) : '';
$gender = isset($_POST['gender']) ? htmlspecialchars($_POST['gender']) : '';
$phone = isset($_POST['phone']) ? htmlspecialchars($_POST['phone']) : '';
$address = isset($_POST['address']) ? htmlspecialchars($_POST['address']) : '';
$birthdate = isset($_POST['birthdate']) ? htmlspecialchars($_POST['birthdate']) : '';
$studentNo = isset($_POST['studentNo']) ? htmlspecialchars($_POST['studentNo']) : '';

// 校验两次密码一致
if ($password !== $password1) {
    echo json_encode(["success" => false, "message" => "两次输入的密码不一致"]);
    exit();
}

// 查询用户名是否重复
$checkSql = "SELECT * FROM users WHERE username = ?";
$stmt = $conn->prepare($checkSql);
$stmt->bind_param("s", $username);
$stmt->execute();
$checkResult = $stmt->get_result();
if ($checkResult->num_rows > 0) {
    echo json_encode(["success" => false, "message" => "用户名已存在"]);
    exit();
}
$stmt->close();

// 插入用户数据
$sql = "INSERT INTO users (username, password, email, gender, phone, address, birthdate, studentNo) 
VALUES (?,?,?,?,?,?,?,?)";
$stmt = $conn->prepare($sql);
$stmt->bind_param("ssssssss",
    $username,
    $password,
    $email,
    $gender,
    $phone,
    $address,
    $birthdate,
    $studentNo
);

if ($stmt->execute()) {
    echo json_encode([
        "success" => true,
        "message" => "注册成功"
    ]);
} else {
    echo json_encode(["success" => false, "message" => "注册失败：" . $stmt->error]);
}

$stmt->close();
$conn->close();
?>