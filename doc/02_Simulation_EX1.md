# 01. Agent로 차동구동 로봇 구동하기

```
로봇청소기처럼 한정된 공간에서 목적지로 이동하고 특정 물체를 잡아 최종 목적지에 물체를 두는 것을 구현한다.  
하나씩 단계별로 구현해보고 최종 형태는 자연어 한 문장으로 명령하면 알아서 동작한다.
모든 코딩은 AI에 맡기고 사람은 구조와 설계에 집중한다.  
로봇은 Turtlebot Waffle로 한다.
```

### 최종 결과 확인
[![Agent 실행 영상](../image/agent.png)](../image/agent.webm)


|필요 스킬|참고 자료|
|---|---|
|IsaacSim|[공식 페이지 설명 참고](https://docs.isaacsim.omniverse.nvidia.com/6.0.0/index.html)|
|Isaac ROS|[공식 페이지 설명 참고](https://docs.isaacsim.omniverse.nvidia.com/6.0.1/nvidia_isaac_ros/isaac_ros_tutorials.html)|
|ROS2/MoveIt/Nav2|[도서 추천](https://product.kyobobook.co.kr/detail/S000061584862)|
|OpenCV|이 예제에서는 큰 지식이 필요없음|

## 로봇의 종류
- 차동구동로봇
- 로봇암
- 드론
- 4족로봇
- 바이패달로봇
- 헥사로봇
- 휴머노이드  
등

## 시뮬레이션의 종류
- Gazebo
- Mujoco
- IsaacSim
- Genesis  
등


## 전체 파이프라인

```mermaid
flowchart TD
    A[출발 물체 확인]
    B[목적지 슬롯 확인]
    C[Nav2 출발 작업대 접근]
    D[정밀 위치 정렬]
    E[RGB 재검출]
    F[MoveIt 물체 집기]
    G[팔 운반 자세 변경]
    H[작업대에서 후진]
    I[Nav2 목적지 접근]
    J[MoveIt 내려놓기]
    K[RGB 결과 확인]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I
    I --> J --> K
```
각 명령을 LLM이 툴 호출 형태로 진행하는 전형적인 Agent라고 보면 된다.
이동 모션은 Nav2에서 생성하고 암 모션은 MoveIt에서 계산한다. 각 모듈간의 통신은 ROS2으로 이루어진다.

크게 3개의 모듈(컨테이너)이 필요하다.
- ROS2  
- IsaacSim  
- Ollama 등 LLM 엔드포인트  
```mermaid
flowchart TD
    USER["사용자 자연어 명령"]

    subgraph LLM["Ollama Container"]
        A["Qwen4"]
    end

    subgraph ROS["ROS2 Jazzy Container"]
        B["LangChain Agent"]
        C["Navigation Tool"]
        D["Move Cube Tool"]
        E["Nav2"]
        F["OpenCV Color Detection"]
        G["좌표 변환 및 IK"]
        H["MoveIt2"]
        I["Trajectory Controller"]

        B --> C
        B --> D
        C --> E
        D --> E
        D --> G
        F --> G
        G --> H
        H --> I
    end

    subgraph ISAAC["Isaac Sim 6.2"]
        J["DriveGraph"]
        K["ArmGraph"]
        L["FingerGraph"]
        M["RGB Camera"]
        N["RTX LiDAR"]
        O["TurtleBot3 Manipulation"]

        J --> O
        K --> O
        L --> O
    end

    USER --> B
    B <--> A
    E --> J
    I --> K
    D --> L
    M --> F
    N --> E
```


## IsaacSim 접속
**IsaacSim 접속법 참고**  
IsaacSim Web Viewer : http://192.168.45.29:8211/  
Rviz2 Web Viewer : http://192.168.45.29:6080/  
ROS2 컨테이너 터미널 접속 : brev 접속 시 ROS2 컨테이너로 바로 접속  

## IsaacSim 화면 설명
![이미지1](../image/1.png)

## Rviz2 화면 설명
![이미지2](../image/2.png)

## IsaacSim 환경 생성

```Python

#isaac 스크립트 에디터에서 실행
import runpy

runpy.run_path(
    "/opt/lab/waffle_drive.py",
    run_name="__main__"
)

```
스크립트를 실행하면 환경이 생성된다.

![이미지3](../image/3.png)

## 실습로봇 구조 설명
로보티즈의 다이나믹셀로 구성된 대표 연구용 로봇
- [TurtleBot3 Waffle Pi](https://github.com/ROBOTIS-GIT/turtlebot3_manipulation)
- OpenMANIPULATOR-X
- 4축 로봇팔
- 양쪽 그리퍼
- RTX LiDAR
- 외부 RGB 카메라


|Joint|기능|
|---|---|
|`wheel_left_joint`|왼쪽 바퀴|
|`wheel_right_joint`|오른쪽 바퀴|
|`joint1`|로봇팔 베이스 회전|
|`joint2`|어깨|
|`joint3`|팔꿈치|
|`joint4`|손목|
|`gripper_left_joint`|왼쪽 손가락|
|`gripper_right_joint`|오른쪽 손가락|


## IsaacSim 액션 그래프 개념 설명


## IsaacSim 플레이 버튼
시뮬레이션 타임 설명

## 키보드 주행 노드 실행 액션그래프 설명

ROS2 컨테이너 터미널 접속해 입력

```bash
source /opt/ros/jazzy/setup.bash
source /opt/lab/ros2_ws/install/setup.bash # 빌드 후 하는 것으로 첫접속 후 1회 실행

ros2 run waffle_nav keys

ros2 topic echo /cmd_vel_manual
```
![drive](../image/drive.png)
## ROS 노드 개념 설명 및 토픽/메세지/액션립 등 설명
ROS2 컨테이너 터미널 접속해 키보드 입력
```bash
ros2 node list
ros2 topic list
```

|Topic|역할|
|---|---|
|`/clock`|시뮬레이션 시간|
|`/odom`|로봇 위치 및 속도|
|`/scan`|라이다 측정값|
|`/cmd_vel_manual`|바퀴 주행 명령|
|`/joint_states`|로봇 관절 상태|
|`/arm_joint_command`|로봇팔 제어|
|`/finger_command`|그리퍼 제어|
|`/camera/image_raw`|RGB 카메라|
|`/camera/camera_info`|카메라 내부 파라미터|


## 카메라 체크 액션그래프 설명
![camera](../image/camera.png)
```mermaid
flowchart TD
    A[RGB Camera] --> B[RGB Image]
    B --> C[HSV 색상 공간 변환]
    C --> D[Red Mask]
    C --> E[Green Mask]
    C --> F[Blue Mask]

    D --> G[Connected Components]
    E --> G
    F --> G

    G --> H[물체 중심 픽셀 계산]
    H --> I[카메라 좌표 역투영]
    I --> J[World XYZ 좌표]
    J --> K["/cell/detections"]
```

카메라 정보 확인  
ROS2 컨테이너 터미널 접속해 입력  
```bash
source /opt/ros/jazzy/setup.bash

ros2 topic echo /camera/camera_info --once
ros2 topic info /camera/image_raw -v
#속도 체크
ros2 topic hz /camera/image_raw -w 10
```


## Rviz2 
Add → By topic → /camera/image_raw → Image → OK


## 암 액션그래프 설명
액션그래프
![arm](../image/arm.png)
```mermaid
flowchart TD
    A[ROS2 Container] -->|/arm_joint_command| B[ROS2 Subscribe Joint State]
    B --> C[Articulation Controller]
    C --> D[joint1]
    C --> E[joint2]
    C --> F[joint3]
    C --> G[joint4]

    H[Isaac Sim Joint State] -->|/joint_states| A
```
조인트 정보
|관절|역할|회전축|단위|
|---|---|---|---|
|joint1|베이스 좌우 회전|Z|rad|
|joint2|어깨|Y|rad|
|joint3|팔꿈치|Y|rad|
|joint4|손목|Y|rad|
|gripper_left_joint|왼쪽 손가락|직선|m|
|gripper_right_joint|오른쪽 손가락|직선|m|

비전 정보를 받아 목표 엔드이펙터로 로봇암을 구동하는 무브잇

```mermaid
flowchart TD
    A[RGB 색상 검출]
    B[World 좌표 계산]
    C[Robot Base 좌표 변환]
    D[4축 해석 IK]
    E[MoveIt2 OMPL]
    F[FollowJointTrajectory]
    G[ROS2 JointState Command]
    H[Isaac Articulation Controller]
    I[Gripper Close]
    J[물체 상승]

    A --> B --> C --> D --> E
    E --> F --> G --> H --> I --> J
```


## 암 구동

ROS2 컨테이너 터미널 접속해 입력
```bash
source /opt/ros/jazzy/setup.bash

ros2 topic echo /joint_states --once

ros2 topic info /arm_joint_command -v
```

컨트롤 
```bash
ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1'], position: [0.5236]}"

ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1'], position: [-0.5236]}"

ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1'], position: [0.0]}"

ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1','joint2','joint3','joint4'],
  position: [0.0,-0.75,0.35,0.85]}"

ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1','joint2','joint3','joint4'],
  position: [0.0,-0.3,0.2,0.3]}"

ros2 topic pub --once /arm_joint_command \
sensor_msgs/msg/JointState \
"{name: ['joint1','joint2','joint3','joint4'],
  position: [0.0,0.0,0.0,0.0]}"
```



## 그리퍼 체크 액션그래프 설명
![gripper](../image/gripper.png)
컨트롤 
```bash
ros2 topic info /finger_command -v

ros2 topic echo /joint_states --once

ros2 topic pub --once /finger_command \
sensor_msgs/msg/JointState \
"{name: ['gripper_left_joint','gripper_right_joint'],
  position: [0.015,0.015]}"

ros2 topic pub --once /finger_command \
sensor_msgs/msg/JointState \
"{name: ['gripper_left_joint','gripper_right_joint'],
  position: [-0.005,-0.005]}"
```



## Nav2 slam 구현
![odo](../image/odo.png)
```mermaid
flowchart TD
    subgraph ISAAC["Isaac Sim"]
        A[RTX LiDAR]
        B[Odometry]
        C[Simulation Time]
        D[DriveGraph]
    end

    subgraph ROS["ROS2 Container"]
        E[Keyboard Teleop]
        F[TF Bridge]
        G[SLAM Toolbox]
        H[Map Saver]
    end

    A -->|/scan| G
    B -->|/odom| F
    C -->|/clock| G
    F -->|/tf| G
    E -->|/cmd_vel_manual| D

    G -->|/map| I[RViz2]
    G -->|/map| H

    H --> J[lab.pgm]
    H --> K[lab.yaml]
```



맵생성을 위해 실행
```bash
source /opt/ros/jazzy/setup.bash

ros2 launch waffle_nav mapping.launch.py # 맵저장까지 실행 유지

ros2 node list
ros2 lifecycle get /slam_toolbox
ros2 topic list
```
생성파일
```
/workspace/waffle_nav/config/
├── nav2.yaml
└── slam.yaml
```

```mermaid
flowchart TD
    A[map] -->|SLAM Toolbox| B[odom]
    B -->|TF Bridge| C[base_link]
    C -->|Static TF| D[base_scan]
```

|좌표계|의미|
|---|---|
|`map`|생성된 지도 기준 좌표|
|`odom`|로봇의 주행 거리 기준 좌표|
|`base_link`|로봇 차체 기준 좌표|
|`base_scan`|LiDAR 기준 좌표|





## Rviz2 
글로벌옵션 fixed frame >> base_scan to map  
Add → By topic → /map → Map → OK  
Add → By display type → TF  

```bash
ros2 param set /rviz use_sim_time true
```

## 키보드로 로봇 이동
Rviz 화면 라이다, IsaacSim 화면을 보면서 이동


맵저장
```bash
source /opt/ros/jazzy/setup.bash

ros2 run waffle_nav save_map
ls -lh /workspace/waffle_nav/maps/ # 파일확인
cat /workspace/waffle_nav/maps/lab.yaml
```

## IsaacSim 중지 후 플레이/mapping.launch.py 종료 후 실행
```bash
ros2 launch waffle_nav navigation.launch.py

ros2 lifecycle get /amcl
ros2 lifecycle get /amcl
```

토픽 확인
```bash
ros2 topic echo /amcl_pose --once

ros2 run tf2_ros tf2_echo map base_link
```

이동테스트
```bash
ros2 run waffle_nav pose goal 1.1 0.8 0
ros2 run waffle_nav pose goal 1.0 0.0 180
ros2 run waffle_nav pose goal -1.0 0.0 180
```

위치 저장
```bash
ros2 run waffle_nav pose goal 0.0 0.0 0
ros2 run waffle_nav pose record 홈
ros2 run waffle_nav pose record 작업대1

cat /workspace/waffle_nav/places.json # 저장 내용 확인
```


```mermaid
flowchart TD
    A[RViz2 목표 지정]
    B[Python 목표 좌표 지정]

    A --> C[BT Navigator]
    B --> C

    C --> D[Global Planner]
    D --> E[경로 생성]
    E --> F[Controller]
    F --> G[Velocity Smoother]
    G --> H[Collision Monitor]
    H --> I["/cmd_vel"]
    I --> J[Velocity Relay]
    J --> K["/cmd_vel_manual"]
    K --> L[Isaac Sim 로봇 이동]

    M[LiDAR] --> N[Costmap]
    N --> D
    N --> F
    M --> H
```
    

Nav2 확인
```bash
ros2 lifecycle get /planner_server
ros2 lifecycle get /controller_server
ros2 lifecycle get /bt_navigator
ros2 lifecycle get /behavior_server
ros2 lifecycle get /velocity_smoother

ros2 action list
```
목록 확인
```
/navigate_to_pose
/compute_path_to_pose
/follow_path
```

Agent로 이동
```bash
source /opt/ros/jazzy/setup.bash
ros2 run waffle_nav agent "홈으로 돌아가"
```

## 무브잇으로 암 구동

```mermaid
flowchart TD
    A[목표 관절각 또는 EE 좌표] --> B[IK 계산]
    B --> C[MoveIt Move Group]
    C --> D[OMPL 경로 계획]
    D --> E[FollowJointTrajectory]
    E --> F[trajectory.py]
    F --> G["/arm_joint_command"]
    G --> H[Isaac Sim ArmGraph]
    H --> I[Articulation Controller]
    I --> J[로봇팔 움직임]
    J --> K["/joint_states"]
    K --> C
```
무브잇 노드 실행
```bash
source /opt/ros/jazzy/setup.bash
ros2 launch waffle_nav arm.launch.py

ros2 node list
ros2 action list
```

목록 확인
```
/move_action
/arm_controller/follow_joint_trajectory
```




### 임의의 엔드이펙터 ik계산

<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
from waffle_nav.model import ik
import math

x = 0.10
y = 0.05
z = 0.31

q = ik(x, y, z)

print("===== Target XYZ =====")
print(x, y, z)

print("===== IK Result =====")

for i, angle in enumerate(q, 1):
    print(
        f"joint{i}: "
        f"{angle:.4f} rad / "
        f"{math.degrees(angle):.2f} deg"
    )
PY
```
</details>

### 임의의 엔드이펙터 ik이동

<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
import rclpy
import math

from rclpy.parameter import Parameter
from waffle_nav.transfer import Task
from waffle_nav.model import ik

rclpy.init()

node = rclpy.create_node(
    "moveit_ik_test",
    parameter_overrides=[
        Parameter("use_sim_time", value=True)
    ]
)

try:
    task = Task(node)
    task.spin(2.0)

    # 목표 EE 좌표
    x = 0.10
    y = 0.05
    z = 0.31

    print("===== Target XYZ =====")
    print(f"X: {x}")
    print(f"Y: {y}")
    print(f"Z: {z}")

    # 역기구학 계산
    q = ik(x, y, z)

    print("===== IK Result =====")

    for i, angle in enumerate(q, 1):
        print(f"joint{i}: {angle:.4f} rad")

    # MoveIt 경로 계획 및 실행
    task.move(q)

    print("===== MoveIt IK SUCCESS =====")

    print("===== Actual Joint State =====")
    for i in range(1, 5):
        print(f"joint{i}: {task.q.get('joint'+str(i))}")

finally:
    node.destroy_node()
    rclpy.shutdown()
PY

```
</details>

### 엔드이펙터 오차 확인

<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
import math
from waffle_nav.transfer import fixture, local

data = fixture()

pose = data["pose"]
tip = data["tip"]

x, y = local(tip[0], tip[1], pose)
z = tip[2]

target = [0.10, 0.05, 0.31]

error = math.dist([x, y, z], target)

print("===== Robot World Pose =====")
print(pose)

print("===== EE World XYZ =====")
print(tip)

print("===== EE Robot XYZ =====")
print(f"X : {x:.4f} m")
print(f"Y : {y:.4f} m")
print(f"Z : {z:.4f} m")

print("===== Position Error =====")
print(f"{error * 1000:.2f} mm")
PY

```
</details>

### OpenCV 노드 확인
```bash
ros2 node list | grep color

ros2 topic hz /cell/detections

ros2 topic echo /cell/detections --once --full-length
```






### OpenCV 검출 좌표

<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
import rclpy
import json
import time
import math

from std_msgs.msg import String
from waffle_nav.transfer import fixture, local
from waffle_nav.model import ik

rclpy.init()
node = rclpy.create_node("vision_ik_check")

result = []

def callback(msg):
    result.append(json.loads(msg.data))

sub = node.create_subscription(
    String,
    "/cell/detections",
    callback,
    1
)

try:
    deadline = time.monotonic() + 10

    while not result and time.monotonic() < deadline:
        rclpy.spin_once(node, timeout_sec=0.2)

    if not result:
        raise RuntimeError("Detection timeout")

    data = result[-1]
    robot = fixture()["pose"]

    print("\n===== Robot World =====")
    print(f"X   : {robot[0]:.4f}")
    print(f"Y   : {robot[1]:.4f}")
    print(f"Yaw : {math.degrees(robot[2]):.2f}")

    objects = data["objects"]

    print("\nDetected objects:", len(objects))

    for obj in objects:

        x, y = local(
            obj["x"],
            obj["y"],
            robot
        )

        z = obj["z"]

        print("\n==========================")
        print("Color   :", obj["color"])
        print("Station :", obj["station"])

        print(
            "World XYZ :",
            round(obj["x"], 4),
            round(obj["y"], 4),
            round(z, 4)
        )

        print(
            "Robot XYZ :",
            round(x, 4),
            round(y, 4),
            round(z, 4)
        )

        for label, height in [
            ("Approach", 0.237),
            ("Pick", z)
        ]:
            try:
                q = ik(x, y, height)

                print(
                    label,
                    "IK OK:",
                    [round(v, 4) for v in q]
                )

            except ValueError as e:
                print(label, "IK FAILED:", e)

finally:
    node.destroy_node()
    rclpy.shutdown()
PY

```
</details>


### 엔드이펙터 이동
![4](../image/4.png)
![5](../image/5.png)
<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
import math
import rclpy

from rclpy.parameter import Parameter
from waffle_nav.transfer import Task, fixture, local
from waffle_nav.model import ik

# =========================
# 설정
# =========================
COLOR = "red"
STATION = 0
APPROACH_Z = 0.237

rclpy.init()

node = rclpy.create_node(
    "vision_moveit_approach",
    parameter_overrides=[
        Parameter("use_sim_time", value=True)
    ]
)

try:
    task = Task(node)
    task.spin(2.0)

    # 1. 카메라 검출
    print("\n[1] RGB Detection")

    objects = task.image()

    targets = [
        obj for obj in objects
        if obj["color"] == COLOR
        and obj["station"] == STATION
    ]

    if len(targets) != 1:
        raise RuntimeError(
            f"Expected one {COLOR} cube, got {len(targets)}"
        )

    target = targets[0]

    print(target)

    # 2. 로봇 실제 위치 확인
    print("\n[2] Robot World Pose")

    robot = fixture()["pose"]

    print(robot)

    # 3. 로봇 기준 좌표 변환
    print("\n[3] Relative XYZ")

    x, y = local(
        target["x"],
        target["y"],
        robot
    )

    z = target["z"]

    print(f"X = {x:.4f}")
    print(f"Y = {y:.4f}")
    print(f"Z = {z:.4f}")

    # 4. IK 사전 계산
    print("\n[4] IK Calculation")

    q_high = ik(x, y, APPROACH_Z)
    q_low = ik(x, y, z)

    print("Approach:", q_high)
    print("Pick    :", q_low)

    # 5. 그리퍼 열기
    print("\n[5] Open Gripper")

    task.grip(0.015)

    task.spin(0.5)

    # 6. 큐브 위로 이동
    print("\n[6] Move Above Cube")

    task.move(q_high)

    task.spin(1.0)

    # 7. 실제 EE 위치 검증
    print("\n[7] TCP Position Check")

    tip = fixture()["tip"]

    goal = [
        target["x"],
        target["y"],
        APPROACH_Z
    ]

    error = math.dist(tip, goal)

    xy_error = math.hypot(
        tip[0] - goal[0],
        tip[1] - goal[1]
    )

    print("Target World XYZ:", goal)
    print("Actual EE XYZ   :", tip)

    print(f"XY Error  : {xy_error*1000:.2f} mm")
    print(f"XYZ Error : {error*1000:.2f} mm")

    if error > 0.016:
        print("WARNING: TCP position error")

    else:
        print("\nAPPROACH SUCCESS")

finally:
    node.destroy_node()
    rclpy.shutdown()
PY

```
</details>

### 박스 잡기
![6](../image/6.png)
<details>
  <summary>코드 보기</summary>

```bash
python3 - <<'PY'
import math
import rclpy

from rclpy.parameter import Parameter
from waffle_nav.transfer import Task, fixture, local
from waffle_nav.model import ik

# 직전에 검출한 빨간 큐브
COLOR = "red"

WORLD_X = 1.1224131944444447
WORLD_Y = 0.685002170138889

CUBE_Z = 0.181
PICK_Z = 0.186
HIGH_Z = 0.237

rclpy.init()

node = rclpy.create_node(
    "red_cube_pick",
    parameter_overrides=[
        Parameter("use_sim_time", value=True)
    ]
)

try:
    task = Task(node)
    task.spin(2.0)

    # 1. 현재 로봇 상태
    print("\n[1] Robot State")

    state = fixture()
    robot = state["pose"]
    tip = state["tip"]

    print("Robot:", robot)
    print("EE:", tip)

    if state.get("held"):
        raise RuntimeError("Already holding an object")

    # 2. 좌표 변환
    print("\n[2] Coordinate Transform")

    x, y = local(WORLD_X, WORLD_Y, robot)

    print(f"Robot X: {x:.4f}")
    print(f"Robot Y: {y:.4f}")

    # 현재 접근 위치 검증
    approach_error = math.dist(
        tip,
        [WORLD_X, WORLD_Y, HIGH_Z]
    )

    if approach_error > 0.016:
        raise RuntimeError("Approach position mismatch")

    # 3. IK 계산
    print("\n[3] IK Calculation")

    q_low = ik(x, y, PICK_Z)
    q_high = ik(x, y, HIGH_Z)

    print("Pick:", q_low)
    print("Lift:", q_high)

    # 4. 그리퍼 하강
    print("\n[4] Lower Gripper")

    task.move(q_low)
    task.spin(0.5)

    # 5. 실제 도착 위치 검증
    print("\n[5] Check TCP")

    tip = fixture()["tip"]

    error = math.dist(
        tip,
        [WORLD_X, WORLD_Y, CUBE_Z]
    )

    print("Actual EE:", tip)
    print(f"TCP Error: {error*1000:.2f} mm")

    if error > 0.016:
        raise RuntimeError("TCP position error")

    # 6. 그리퍼 닫기
    print("\n[6] Close Gripper")

    task.grip(-0.005)
    task.spin(0.3)

    # 7. 시뮬레이션 보조 파지
    print("\n[7] Attach Cube")

    result = fixture("pick", COLOR)

    print("Held:", result.get("held"))

    if result.get("held") != COLOR:
        raise RuntimeError("Grasp failed")

    # 8. 큐브 들어 올리기
    print("\n[8] Lift Cube")

    task.move(q_high)
    task.spin(1.0)

    # 9. 최종 상태 확인
    print("\n[9] Final State")

    state = fixture()

    print("Held:", state.get("held"))
    print("EE:", state["tip"])

    if (
        state.get("held") == COLOR
        and state["tip"][2] > 0.215
    ):
        print("\n===== PICK SUCCESS =====")
    else:
        print("\n===== CHECK GRASP =====")

finally:
    node.destroy_node()
    rclpy.shutdown()
PY
```
</details>


## 에이전트 구동

네비게이션 노드와 무브잇 노드를 실행 후 아래의 스크립트를 하나씩 실행해본다.
위에서 구현한 작업들을 하나씩 실행하는 파이프라인으로 묶고, 실행 명령어는 자연어로 입력한다. 에이전트는 랭체인으로 간단히 구현하고 ROS패키지 안에 실행한다.

```bash
source /opt/ros/jazzy/setup.bash
ros2 launch waffle_nav arm.launch.py
AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대1의 빨강색 큐브를 작업대2으로 옮겨줘"

AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대1의 초록색 큐브를 작업대3으로 옮겨줘"

AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대1에 있는 파란색 큐브를 작업대4로 이동시켜줘"


AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대3의 초록색 큐브를 작업대1로 옮겨줘"

AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대2의 빨간색 블록을 작업대1로 가져다줘"

AGENT_FORCE_LLM=1 \
ros2 run waffle_nav agent \
"작업대4에 있는 파란색 큐브를 작업대1로 이동시켜줘"
```



현재 에이전트는 자연어 입력을 ros2 파이프라인 "ros2 run waffle_nav transfer green 0 2"로 변환하는 역할만 하고 있다. 그래서 오류발생 대응이나 중간에 이어서 작업하는 등이 구현되지 않는다.


### 최종 플로우 예시
```mermaid
flowchart TD
    A[사용자 자연어 명령] --> B[LangChain + Ollama]
    B --> C[작업 계획 생성]
    C --> D[Agent Executor]
    D --> E[Tool 선택 및 실행]
    E --> F[실행 결과 관찰]
    F --> G{결과 판단}
    G -->|성공| H[작업 상태 저장]
    H --> I{전체 작업 완료?}
    I -->|아니오| D
    I -->|완료| J[사용자에게 결과 보고]
    G -->|실패| K[복구 행동 판단]
    K -->|재시도| E
    K -->|위치 보정| L[회전 또는 후진]
    L --> F
    K -->|복구 불가능| M[현재 단계 저장 및 정지]
    M -->|재개| D

    style B fill:#dbeafe,color:#1e40af
    style D fill:#dbeafe,color:#1e40af
    style K fill:#fef3c7,color:#92400e
    style J fill:#dcfce7,color:#166534
    style M fill:#fee2e2,color:#991b1b
```


작업 프로세스를 에이전트가 생성해 하나씩 차례대로 실행하고 한단계 결과마다 결과를 판단하여 재실행이나 회전 등 알아서 실행하도록 하고 실패 시에도 실패 구간에서 알아서 재실행하는 등 에이전트가 툴을 호출하는 씩으로 구성하는 것은 숙제로 하고 강의을 끝낸다.



## 부록. 전체 강의 로드맵

| 강의 | 주제 | 주요 내용 |
|---|---|---|
| 01 | Physical AI Overview | 전체 구조, VLM, VLA, RL, Agent |
| **02** | **simulation sample : 차동구동 로봇** | **nav2, moveit, ros2, isaacsim** |
| 03 | simulation sample : 바이패달로봇 강화학습 | microduck, kbot, mujoco, mjlab, isaaclab |
| 04 | simulation sample : 로봇암 모방학습 | lerobot, so101 |
| 05 | simulation sample : 휴머노이드 모션 강화학습 | sapience, unitree , kimodo, andy, proto motion |
| 06 | Sim2Real 기초 | fusion, 설계, 모터 세팅, 모터 제어, 통신, urdf |
| 07 | 소프트웨어엔지니어의 로드맵 : 모방학습 데이터 처리 | 전처리, 리타겟팅, VR |
| 08 | 소프트웨어엔지니어의 로드맵 : 로봇앱 개발 | 모니터링, 컨트롤, 학습관리 |
| 09 | 소프트웨어엔지니어의 로드맵 : 센서 통신 / 비동기추론 | 최적화 |
| 10 | 협동 로봇 | 미정 |
