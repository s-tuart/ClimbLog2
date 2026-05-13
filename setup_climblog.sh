#!/bin/bash
set -e

echo "Creating ClimbLog project structure..."

# ── Directory structure ────────────────────────────────────────────────────────
mkdir -p app/src/main/java/com/climblog/data
mkdir -p app/src/main/java/com/climblog/ui/screens
mkdir -p app/src/main/java/com/climblog/viewmodel
mkdir -p app/src/main/res/values
mkdir -p gradle

# ── gradle/libs.versions.toml ─────────────────────────────────────────────────
cat > gradle/libs.versions.toml << 'EOF'
[versions]
agp = "8.5.2"
kotlin = "2.0.0"
coreKtx = "1.13.1"
lifecycleRuntimeKtx = "2.8.4"
activityCompose = "1.9.1"
composeBom = "2024.08.00"
navigationCompose = "2.7.7"
roomVersion = "2.6.1"
kspVersion = "2.0.0-1.0.23"
gson = "2.11.0"

[libraries]
androidx-core-ktx = { group = "androidx.core", name = "core-ktx", version.ref = "coreKtx" }
androidx-lifecycle-runtime-ktx = { group = "androidx.lifecycle", name = "lifecycle-runtime-ktx", version.ref = "lifecycleRuntimeKtx" }
androidx-lifecycle-viewmodel-compose = { group = "androidx.lifecycle", name = "lifecycle-viewmodel-compose", version.ref = "lifecycleRuntimeKtx" }
androidx-activity-compose = { group = "androidx.activity", name = "activity-compose", version.ref = "activityCompose" }
androidx-compose-bom = { group = "androidx.compose", name = "compose-bom", version.ref = "composeBom" }
androidx-ui = { group = "androidx.compose.ui", name = "ui" }
androidx-ui-graphics = { group = "androidx.compose.ui", name = "ui-graphics" }
androidx-ui-tooling = { group = "androidx.compose.ui", name = "ui-tooling" }
androidx-ui-tooling-preview = { group = "androidx.compose.ui", name = "ui-tooling-preview" }
androidx-material3 = { group = "androidx.compose.material3", name = "material3" }
androidx-material-icons-extended = { group = "androidx.compose.material", name = "material-icons-extended" }
androidx-navigation-compose = { group = "androidx.navigation", name = "navigation-compose", version.ref = "navigationCompose" }
androidx-room-runtime = { group = "androidx.room", name = "room-runtime", version.ref = "roomVersion" }
androidx-room-ktx = { group = "androidx.room", name = "room-ktx", version.ref = "roomVersion" }
androidx-room-compiler = { group = "androidx.room", name = "room-compiler", version.ref = "roomVersion" }
gson = { group = "com.google.code.gson", name = "gson", version.ref = "gson" }

[plugins]
android-application = { id = "com.android.application", version.ref = "agp" }
kotlin-android = { id = "org.jetbrains.kotlin.android", version.ref = "kotlin" }
kotlin-compose = { id = "org.jetbrains.kotlin.plugin.compose", version.ref = "kotlin" }
ksp = { id = "com.google.devtools.ksp", version.ref = "kspVersion" }
EOF

# ── settings.gradle.kts ───────────────────────────────────────────────────────
cat > settings.gradle.kts << 'EOF'
pluginManagement {
    repositories {
        google {
            content {
                includeGroupByRegex("com\\.android.*")
                includeGroupByRegex("com\\.google.*")
                includeGroupByRegex("androidx.*")
            }
        }
        mavenCentral()
        gradlePluginPortal()
    }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories {
        google()
        mavenCentral()
    }
}
rootProject.name = "ClimbLog"
include(":app")
EOF

# ── build.gradle.kts (root) ───────────────────────────────────────────────────
cat > build.gradle.kts << 'EOF'
plugins {
    alias(libs.plugins.android.application) apply false
    alias(libs.plugins.kotlin.android) apply false
    alias(libs.plugins.kotlin.compose) apply false
}
EOF

# ── app/build.gradle.kts ──────────────────────────────────────────────────────
cat > app/build.gradle.kts << 'EOF'
plugins {
    alias(libs.plugins.android.application)
    alias(libs.plugins.kotlin.android)
    alias(libs.plugins.kotlin.compose)
    alias(libs.plugins.ksp)
}

android {
    namespace = "com.climblog"
    compileSdk = 35

    defaultConfig {
        applicationId = "com.climblog"
        minSdk = 26
        targetSdk = 35
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
        }
    }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }
    kotlinOptions {
        jvmTarget = "11"
    }
    buildFeatures {
        compose = true
    }
}

dependencies {
    implementation(libs.androidx.core.ktx)
    implementation(libs.androidx.lifecycle.runtime.ktx)
    implementation(libs.androidx.lifecycle.viewmodel.compose)
    implementation(libs.androidx.activity.compose)
    implementation(platform(libs.androidx.compose.bom))
    implementation(libs.androidx.ui)
    implementation(libs.androidx.ui.graphics)
    implementation(libs.androidx.ui.tooling.preview)
    implementation(libs.androidx.material3)
    implementation(libs.androidx.material.icons.extended)
    implementation(libs.androidx.navigation.compose)
    implementation(libs.androidx.room.runtime)
    implementation(libs.androidx.room.ktx)
    implementation(libs.gson)
    ksp(libs.androidx.room.compiler)
    debugImplementation(libs.androidx.ui.tooling)
}
EOF

# ── gradle wrapper ────────────────────────────────────────────────────────────
mkdir -p gradle/wrapper
cat > gradle/wrapper/gradle-wrapper.properties << 'EOF'
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.7-bin.zip
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
EOF

cat > gradlew << 'EOF'
#!/bin/sh
exec gradle "$@"
EOF
chmod +x gradlew

# ── AndroidManifest.xml ───────────────────────────────────────────────────────
cat > app/src/main/AndroidManifest.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <application
        android:allowBackup="true"
        android:label="ClimbLog"
        android:supportsRtl="true"
        android:theme="@style/Theme.ClimbLog">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:label="ClimbLog"
            android:theme="@style/Theme.ClimbLog">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

# ── themes.xml ────────────────────────────────────────────────────────────────
cat > app/src/main/res/values/themes.xml << 'EOF'
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <style name="Theme.ClimbLog" parent="android:Theme.Material.Light.NoActionBar" />
</resources>
EOF

# ── ClimbData.kt ──────────────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/data/ClimbData.kt << 'EOF'
package com.climblog.data

import androidx.room.*
import kotlinx.coroutines.flow.Flow

enum class ClimbGrade(val label: String, val basePoints: Int) {
    FOUR("4", 10), FOUR_PLUS("4+", 15), FIVE("5", 20), FIVE_PLUS("5+", 28),
    SIX_A("6a", 40), SIX_A_PLUS("6a+", 52), SIX_B("6b", 66), SIX_B_PLUS("6b+", 82),
    SIX_C("6c", 100), SIX_C_PLUS("6c+", 120), SEVEN_A("7a", 142), SEVEN_A_PLUS("7a+", 167),
    SEVEN_B("7b", 195), SEVEN_B_PLUS("7b+", 226), SEVEN_C("7c", 260), SEVEN_C_PLUS("7c+", 298),
    EIGHT_A("8a", 340), EIGHT_A_PLUS("8a+", 386), EIGHT_B("8b", 436), EIGHT_B_PLUS("8b+", 491),
    EIGHT_C("8c", 551), EIGHT_C_PLUS("8c+", 616), NINE_A("9a", 686);
    companion object { fun fromLabel(label: String) = entries.first { it.label == label } }
}

enum class ClimbStyle(val label: String, val multiplier: Double) {
    TOP_ROPE("Top Rope", 0.7), LEAD("Lead", 1.0)
}

fun successMultiplier(falls: Int, completed: Boolean): Double {
    if (!completed) return 0.5
    return when (falls) { 0 -> 1.0; else -> maxOf(0.1, 1.0 - falls * 0.1) }
}

fun calculatePoints(grade: ClimbGrade, style: ClimbStyle, falls: Int, completed: Boolean): Double =
    grade.basePoints * style.multiplier * successMultiplier(falls, completed)

@Entity(tableName = "sessions")
data class Session(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val date: String,
    val notes: String = ""
)

@Entity(
    tableName = "ascents",
    foreignKeys = [ForeignKey(Session::class, ["id"], ["sessionId"], onDelete = ForeignKey.CASCADE)],
    indices = [Index("sessionId")]
)
data class Ascent(
    @PrimaryKey(autoGenerate = true) val id: Long = 0,
    val sessionId: Long,
    val gradeLabel: String,
    val styleLabel: String,
    val falls: Int,
    val completed: Boolean,
    val points: Double
) {
    val grade: ClimbGrade get() = ClimbGrade.fromLabel(gradeLabel)
    val style: ClimbStyle get() = ClimbStyle.entries.first { it.label == styleLabel }
}

data class SessionWithAscents(
    @Embedded val session: Session,
    @Relation(parentColumn = "id", entityColumn = "sessionId") val ascents: List<Ascent>
) { val totalPoints: Double get() = ascents.sumOf { it.points } }

@Dao
interface SessionDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE) suspend fun insert(session: Session): Long
    @Delete suspend fun delete(session: Session)
    @Transaction @Query("SELECT * FROM sessions ORDER BY date DESC")
    fun allSessionsWithAscents(): Flow<List<SessionWithAscents>>
}

@Dao
interface AscentDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE) suspend fun insert(ascent: Ascent): Long
    @Delete suspend fun delete(ascent: Ascent)
}

@Database(entities = [Session::class, Ascent::class], version = 1, exportSchema = false)
abstract class ClimbDatabase : RoomDatabase() {
    abstract fun sessionDao(): SessionDao
    abstract fun ascentDao(): AscentDao
    companion object {
        @Volatile private var INSTANCE: ClimbDatabase? = null
        fun get(context: android.content.Context): ClimbDatabase =
            INSTANCE ?: synchronized(this) {
                INSTANCE ?: Room.databaseBuilder(context.applicationContext, ClimbDatabase::class.java, "climb_log.db")
                    .build().also { INSTANCE = it }
            }
    }
}
EOF

# ── ClimbViewModel.kt ─────────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/viewmodel/ClimbViewModel.kt << 'EOF'
package com.climblog.viewmodel

import android.app.Application
import androidx.lifecycle.AndroidViewModel
import androidx.lifecycle.viewModelScope
import com.climblog.data.*
import kotlinx.coroutines.flow.*
import kotlinx.coroutines.launch
import java.time.LocalDate

class ClimbViewModel(app: Application) : AndroidViewModel(app) {
    private val db = ClimbDatabase.get(app)
    private val sessionDao = db.sessionDao()
    private val ascentDao = db.ascentDao()

    val sessionsWithAscents: StateFlow<List<SessionWithAscents>> =
        sessionDao.allSessionsWithAscents()
            .stateIn(viewModelScope, SharingStarted.WhileSubscribed(5_000), emptyList())

    fun createSession(date: LocalDate = LocalDate.now(), notes: String = "") {
        viewModelScope.launch { sessionDao.insert(Session(date = date.toString(), notes = notes)) }
    }

    fun deleteSession(session: Session) { viewModelScope.launch { sessionDao.delete(session) } }

    fun addAscent(sessionId: Long, grade: ClimbGrade, style: ClimbStyle, falls: Int, completed: Boolean) {
        val pts = calculatePoints(grade, style, falls, completed)
        viewModelScope.launch {
            ascentDao.insert(Ascent(sessionId = sessionId, gradeLabel = grade.label,
                styleLabel = style.label, falls = falls, completed = completed, points = pts))
        }
    }

    fun deleteAscent(ascent: Ascent) { viewModelScope.launch { ascentDao.delete(ascent) } }

    fun chartData(sessions: List<SessionWithAscents>): List<Pair<String, Double>> =
        sessions.sortedBy { it.session.date }.map { it.session.date.takeLast(5) to it.totalPoints }
}
EOF

# ── Theme.kt ──────────────────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/ui/Theme.kt << 'EOF'
package com.climblog.ui

import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

val StoneBlack    = Color(0xFF1A1A1A)
val ChalkWhite    = Color(0xFFF5F2EE)
val LimestoneGrey = Color(0xFF8A8480)
val CragOrange    = Color(0xFFE8622A)
val TopRopeBlue   = Color(0xFF3A7BD5)
val SendGreen     = Color(0xFF3DAA6A)
val FallRed       = Color(0xFFD94F3D)

private val DarkColorScheme = darkColorScheme(
    primary      = CragOrange,  onPrimary  = ChalkWhite,
    secondary    = TopRopeBlue, onSecondary = ChalkWhite,
    tertiary     = SendGreen,
    background   = StoneBlack,
    surface      = Color(0xFF262421),
    onBackground = ChalkWhite,  onSurface  = ChalkWhite,
    outline      = LimestoneGrey, error    = FallRed
)

@Composable
fun ClimbLogTheme(content: @Composable () -> Unit) {
    MaterialTheme(colorScheme = DarkColorScheme, typography = Typography(), content = content)
}
EOF

# ── SessionsScreen.kt ─────────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/ui/screens/SessionsScreen.kt << 'EOF'
package com.climblog.ui.screens

import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.climblog.data.SessionWithAscents
import com.climblog.viewmodel.ClimbViewModel
import kotlin.math.roundToInt

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SessionsScreen(
    sessions: List<SessionWithAscents>,
    viewModel: ClimbViewModel,
    onOpenSession: (Long) -> Unit,
    onOpenChart: () -> Unit
) {
    var showNewSessionDialog by remember { mutableStateOf(false) }
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("🧗 ClimbLog", fontWeight = FontWeight.Bold, fontSize = 22.sp) },
                actions = { IconButton(onClick = onOpenChart) { Icon(Icons.Default.BarChart, "Chart") } },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface)
            )
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(
                onClick = { showNewSessionDialog = true },
                icon = { Icon(Icons.Default.Add, null) },
                text = { Text("New Session") },
                containerColor = MaterialTheme.colorScheme.primary
            )
        }
    ) { padding ->
        if (sessions.isEmpty()) {
            Box(Modifier.fillMaxSize().padding(padding), contentAlignment = Alignment.Center) {
                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                    Text("🪨", fontSize = 48.sp)
                    Spacer(Modifier.height(12.dp))
                    Text("No sessions yet", style = MaterialTheme.typography.titleMedium, color = MaterialTheme.colorScheme.outline)
                    Text("Tap + to log your first climb", color = MaterialTheme.colorScheme.outline, fontSize = 13.sp)
                }
            }
        } else {
            LazyColumn(Modifier.fillMaxSize().padding(padding),
                contentPadding = PaddingValues(horizontal = 16.dp, vertical = 12.dp),
                verticalArrangement = Arrangement.spacedBy(10.dp)) {
                items(sessions, key = { it.session.id }) { swa ->
                    SessionCard(swa = swa, onClick = { onOpenSession(swa.session.id) },
                        onDelete = { viewModel.deleteSession(swa.session) })
                }
            }
        }
    }
    if (showNewSessionDialog) {
        AlertDialog(onDismissRequest = { showNewSessionDialog = false },
            title = { Text("New Session") },
            text = { Text("Start a new climbing session for today?") },
            confirmButton = { Button(onClick = { viewModel.createSession(); showNewSessionDialog = false }) { Text("Start Session") } },
            dismissButton = { TextButton(onClick = { showNewSessionDialog = false }) { Text("Cancel") } })
    }
}

@Composable
private fun SessionCard(swa: SessionWithAscents, onClick: () -> Unit, onDelete: () -> Unit) {
    var showDelete by remember { mutableStateOf(false) }
    Card(modifier = Modifier.fillMaxWidth().clickable(onClick = onClick),
        colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface),
        elevation = CardDefaults.cardElevation(2.dp)) {
        Row(Modifier.padding(horizontal = 16.dp, vertical = 14.dp), verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text(swa.session.date, style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                Spacer(Modifier.height(4.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Surface(shape = MaterialTheme.shapes.small, color = MaterialTheme.colorScheme.background, tonalElevation = 2.dp) {
                        Text("${swa.ascents.size} routes", modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp), fontSize = 12.sp)
                    }
                    Surface(shape = MaterialTheme.shapes.small, color = MaterialTheme.colorScheme.background, tonalElevation = 2.dp) {
                        Text("${swa.totalPoints.roundToInt()} pts", modifier = Modifier.padding(horizontal = 8.dp, vertical = 3.dp),
                            fontSize = 12.sp, color = MaterialTheme.colorScheme.primary, fontWeight = FontWeight.Medium)
                    }
                }
            }
            IconButton(onClick = { showDelete = true }) {
                Icon(Icons.Default.DeleteOutline, "Delete", tint = MaterialTheme.colorScheme.outline)
            }
        }
    }
    if (showDelete) {
        AlertDialog(onDismissRequest = { showDelete = false },
            title = { Text("Delete session?") },
            text = { Text("This will remove all ascents in this session.") },
            confirmButton = { TextButton(onClick = { onDelete(); showDelete = false }) { Text("Delete", color = MaterialTheme.colorScheme.error) } },
            dismissButton = { TextButton(onClick = { showDelete = false }) { Text("Cancel") } })
    }
}
EOF

# ── SessionDetailScreen.kt ────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/ui/screens/SessionDetailScreen.kt << 'EOF'
package com.climblog.ui.screens

import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.*
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.climblog.data.*
import com.climblog.ui.FallRed
import com.climblog.ui.SendGreen
import com.climblog.ui.TopRopeBlue
import com.climblog.viewmodel.ClimbViewModel
import kotlin.math.roundToInt

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun SessionDetailScreen(swa: SessionWithAscents, viewModel: ClimbViewModel, onBack: () -> Unit) {
    var showAddDialog by remember { mutableStateOf(false) }
    Scaffold(
        topBar = {
            TopAppBar(title = { Text(swa.session.date, fontWeight = FontWeight.Bold) },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, "Back") } },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface))
        },
        floatingActionButton = {
            ExtendedFloatingActionButton(onClick = { showAddDialog = true },
                icon = { Icon(Icons.Default.Add, null) }, text = { Text("Log Ascent") },
                containerColor = MaterialTheme.colorScheme.primary)
        }
    ) { padding ->
        LazyColumn(Modifier.fillMaxSize().padding(padding),
            contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(8.dp)) {
            item {
                val sends = swa.ascents.count { it.completed && it.falls == 0 }
                Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.primary),
                    elevation = CardDefaults.cardElevation(4.dp)) {
                    Row(Modifier.fillMaxWidth().padding(16.dp), horizontalArrangement = Arrangement.SpaceAround) {
                        listOf("Total Pts" to swa.totalPoints.roundToInt().toString(),
                            "Routes" to swa.ascents.size.toString(), "Clean Sends" to sends.toString()).forEach { (label, value) ->
                            Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                Text(value, fontSize = 22.sp, fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.onPrimary)
                                Text(label, fontSize = 11.sp, color = MaterialTheme.colorScheme.onPrimary.copy(alpha = 0.8f))
                            }
                        }
                    }
                }
                Spacer(Modifier.height(8.dp))
            }
            if (swa.ascents.isEmpty()) {
                item {
                    Box(Modifier.fillMaxWidth().padding(top = 40.dp), contentAlignment = Alignment.Center) {
                        Text("No ascents yet.\nTap + to add your first route.",
                            color = MaterialTheme.colorScheme.outline, textAlign = TextAlign.Center)
                    }
                }
            } else {
                items(swa.ascents, key = { it.id }) { ascent ->
                    var confirmDelete by remember { mutableStateOf(false) }
                    Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)) {
                        Row(Modifier.fillMaxWidth().padding(horizontal = 14.dp, vertical = 10.dp),
                            verticalAlignment = Alignment.CenterVertically) {
                            Surface(color = MaterialTheme.colorScheme.primary, shape = MaterialTheme.shapes.small) {
                                Text(ascent.gradeLabel, modifier = Modifier.padding(horizontal = 10.dp, vertical = 4.dp),
                                    fontWeight = FontWeight.Bold, fontSize = 15.sp, color = MaterialTheme.colorScheme.onPrimary)
                            }
                            Spacer(Modifier.width(8.dp))
                            val styleColor = if (ascent.styleLabel == "Lead") TopRopeBlue else MaterialTheme.colorScheme.secondary
                            Surface(color = styleColor.copy(alpha = 0.2f), shape = MaterialTheme.shapes.small) {
                                Text(ascent.styleLabel, modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp),
                                    fontSize = 12.sp, color = styleColor, fontWeight = FontWeight.Medium)
                            }
                            Spacer(Modifier.width(8.dp))
                            val (resultText, resultColor) = when {
                                !ascent.completed -> "DNF" to FallRed
                                ascent.falls == 0 -> "Clean ✓" to SendGreen
                                else -> "${ascent.falls}f" to MaterialTheme.colorScheme.tertiary
                            }
                            Surface(color = resultColor.copy(alpha = 0.15f), shape = MaterialTheme.shapes.small) {
                                Text(resultText, modifier = Modifier.padding(horizontal = 8.dp, vertical = 4.dp),
                                    fontSize = 12.sp, color = resultColor, fontWeight = FontWeight.Medium)
                            }
                            Spacer(Modifier.weight(1f))
                            Text("${ascent.points.roundToInt()} pts", fontWeight = FontWeight.Bold)
                            IconButton(onClick = { confirmDelete = true }, modifier = Modifier.size(36.dp)) {
                                Icon(Icons.Default.Close, "Remove", tint = MaterialTheme.colorScheme.outline,
                                    modifier = Modifier.size(16.dp))
                            }
                        }
                    }
                    if (confirmDelete) {
                        AlertDialog(onDismissRequest = { confirmDelete = false },
                            text = { Text("Remove this ascent?") },
                            confirmButton = { TextButton(onClick = { viewModel.deleteAscent(ascent); confirmDelete = false }) {
                                Text("Remove", color = MaterialTheme.colorScheme.error) } },
                            dismissButton = { TextButton(onClick = { confirmDelete = false }) { Text("Cancel") } })
                    }
                }
            }
        }
    }
    if (showAddDialog) {
        AddAscentDialog(onAdd = { grade, style, falls, completed ->
            viewModel.addAscent(swa.session.id, grade, style, falls, completed); showAddDialog = false
        }, onDismiss = { showAddDialog = false })
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun AddAscentDialog(onAdd: (ClimbGrade, ClimbStyle, Int, Boolean) -> Unit, onDismiss: () -> Unit) {
    var selectedGrade by remember { mutableStateOf(ClimbGrade.SIX_A) }
    var selectedStyle by remember { mutableStateOf(ClimbStyle.LEAD) }
    var completed by remember { mutableStateOf(true) }
    var falls by remember { mutableStateOf(0) }
    var gradeExpanded by remember { mutableStateOf(false) }
    val previewPoints = calculatePoints(selectedGrade, selectedStyle, falls, completed)

    AlertDialog(onDismissRequest = onDismiss,
        title = { Text("Log Ascent", fontWeight = FontWeight.Bold) },
        text = {
            Column(verticalArrangement = Arrangement.spacedBy(14.dp)) {
                ExposedDropdownMenuBox(expanded = gradeExpanded, onExpandedChange = { gradeExpanded = it }) {
                    OutlinedTextField(value = selectedGrade.label, onValueChange = {}, readOnly = true,
                        label = { Text("Grade") }, trailingIcon = { ExposedDropdownMenuDefaults.TrailingIcon(gradeExpanded) },
                        modifier = Modifier.menuAnchor().fillMaxWidth())
                    ExposedDropdownMenu(expanded = gradeExpanded, onDismissRequest = { gradeExpanded = false }) {
                        ClimbGrade.entries.forEach { grade ->
                            DropdownMenuItem(text = {
                                Row {
                                    Text(grade.label, modifier = Modifier.width(60.dp), fontWeight = FontWeight.Bold)
                                    Text("${grade.basePoints} base pts", color = MaterialTheme.colorScheme.outline, fontSize = 12.sp)
                                }
                            }, onClick = { selectedGrade = grade; gradeExpanded = false })
                        }
                    }
                }
                Text("Style", style = MaterialTheme.typography.labelMedium)
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    ClimbStyle.entries.forEach { style ->
                        FilterChip(selected = selectedStyle == style, onClick = { selectedStyle = style },
                            label = { Text("${style.label} (×${style.multiplier})") })
                    }
                }
                Text("Result", style = MaterialTheme.typography.labelMedium)
                Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    Switch(checked = completed, onCheckedChange = { completed = it; if (!it) falls = 0 })
                    Text(if (completed) "Topped" else "Did not complete (DNF)")
                }
                if (completed) {
                    Text("Falls", style = MaterialTheme.typography.labelMedium)
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        FilledIconButton(onClick = { if (falls > 0) falls-- }, enabled = falls > 0) {
                            Icon(Icons.Default.Remove, "Fewer falls") }
                        Text(falls.toString(), fontSize = 22.sp, fontWeight = FontWeight.Bold,
                            modifier = Modifier.width(40.dp), textAlign = TextAlign.Center)
                        FilledIconButton(onClick = { falls++ }) { Icon(Icons.Default.Add, "More falls") }
                        Text("×${String.format("%.1f", successMultiplier(falls, completed))}",
                            color = MaterialTheme.colorScheme.outline, fontSize = 13.sp)
                    }
                }
                HorizontalDivider()
                Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceBetween,
                    verticalAlignment = Alignment.CenterVertically) {
                    Text("Points earned:", fontWeight = FontWeight.Medium)
                    Text("${previewPoints.roundToInt()} pts", fontWeight = FontWeight.Bold,
                        fontSize = 20.sp, color = MaterialTheme.colorScheme.primary)
                }
            }
        },
        confirmButton = { Button(onClick = { onAdd(selectedGrade, selectedStyle, falls, completed) }) { Text("Add Ascent") } },
        dismissButton = { TextButton(onClick = onDismiss) { Text("Cancel") } })
}
EOF

# ── ProgressChartScreen.kt ────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/ui/screens/ProgressChartScreen.kt << 'EOF'
package com.climblog.ui.screens

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.climblog.data.SessionWithAscents
import com.climblog.ui.CragOrange
import com.climblog.ui.LimestoneGrey
import com.climblog.viewmodel.ClimbViewModel
import kotlin.math.roundToInt

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun ProgressChartScreen(sessions: List<SessionWithAscents>, viewModel: ClimbViewModel, onBack: () -> Unit) {
    val chartData = viewModel.chartData(sessions)
    Scaffold(
        topBar = {
            TopAppBar(title = { Text("Progress", fontWeight = FontWeight.Bold) },
                navigationIcon = { IconButton(onClick = onBack) { Icon(Icons.Default.ArrowBack, "Back") } },
                colors = TopAppBarDefaults.topAppBarColors(containerColor = MaterialTheme.colorScheme.surface))
        }
    ) { padding ->
        Column(Modifier.fillMaxSize().padding(padding).verticalScroll(rememberScrollState()).padding(16.dp),
            verticalArrangement = Arrangement.spacedBy(20.dp)) {
            if (chartData.isEmpty()) {
                Box(Modifier.fillMaxWidth().height(300.dp), contentAlignment = Alignment.Center) {
                    Text("No sessions yet to chart.", color = MaterialTheme.colorScheme.outline)
                }
            } else {
                Text("Points per Session", style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.Bold)
                BarChart(data = chartData, modifier = Modifier.fillMaxWidth().height(280.dp))
                val allPoints = sessions.map { it.totalPoints }
                Card(colors = CardDefaults.cardColors(containerColor = MaterialTheme.colorScheme.surface)) {
                    Column(Modifier.padding(16.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                        Text("Lifetime Stats", fontWeight = FontWeight.Bold)
                        Row(Modifier.fillMaxWidth(), horizontalArrangement = Arrangement.SpaceAround) {
                            listOf("Sessions" to sessions.size.toString(),
                                "Ascents" to sessions.sumOf { it.ascents.size }.toString(),
                                "Best" to (allPoints.maxOrNull() ?: 0.0).roundToInt().toString(),
                                "Avg" to allPoints.average().roundToInt().toString()).forEach { (label, value) ->
                                Column(horizontalAlignment = Alignment.CenterHorizontally) {
                                    Text(value, fontWeight = FontWeight.Bold, fontSize = 18.sp, color = MaterialTheme.colorScheme.primary)
                                    Text(label, fontSize = 11.sp, color = MaterialTheme.colorScheme.outline)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}

@Composable
fun BarChart(data: List<Pair<String, Double>>, modifier: Modifier = Modifier,
             barColor: Color = CragOrange, labelColor: Color = LimestoneGrey) {
    if (data.isEmpty()) return
    val maxVal = data.maxOf { it.second }.coerceAtLeast(1.0)
    BoxWithConstraints(modifier) {
        Canvas(modifier = Modifier.fillMaxSize()) {
            val labelAreaHeight = 40f
            val chartHeight = size.height - labelAreaHeight
            val barCount = data.size
            val barWidth = (size.width / barCount) * 0.6f
            val barSpacing = (size.width / barCount) * 0.4f
            for (i in 0..4) {
                val y = chartHeight - (chartHeight * i / 4)
                drawLine(color = labelColor.copy(alpha = 0.2f), start = Offset(0f, y), end = Offset(size.width, y), strokeWidth = 1f)
            }
            data.forEachIndexed { index, (_, value) ->
                val barHeight = (value / maxVal * chartHeight).toFloat()
                val left = index * (barWidth + barSpacing) + barSpacing / 2
                drawRoundRect(color = barColor, topLeft = Offset(left, chartHeight - barHeight),
                    size = Size(barWidth, barHeight), cornerRadius = CornerRadius(6f, 6f))
            }
        }
        Row(Modifier.align(Alignment.BottomStart).fillMaxWidth().height(40.dp),
            horizontalArrangement = Arrangement.SpaceAround) {
            data.forEach { (label, _) ->
                Text(label, fontSize = 9.sp, color = MaterialTheme.colorScheme.outline,
                    maxLines = 1, modifier = Modifier.weight(1f), textAlign = TextAlign.Center)
            }
        }
    }
}
EOF

# ── MainActivity.kt ───────────────────────────────────────────────────────────
cat > app/src/main/java/com/climblog/MainActivity.kt << 'EOF'
package com.climblog

import android.os.Bundle
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.compose.runtime.*
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.navigation.compose.*
import com.climblog.ui.ClimbLogTheme
import com.climblog.ui.screens.*
import com.climblog.viewmodel.ClimbViewModel

class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent { ClimbLogTheme { ClimbLogApp() } }
    }
}

@Composable
fun ClimbLogApp() {
    val navController = rememberNavController()
    val viewModel: ClimbViewModel = viewModel()
    val sessions by viewModel.sessionsWithAscents.collectAsStateWithLifecycle()
    NavHost(navController = navController, startDestination = "sessions") {
        composable("sessions") {
            SessionsScreen(sessions = sessions, viewModel = viewModel,
                onOpenSession = { id -> navController.navigate("session/$id") },
                onOpenChart = { navController.navigate("chart") })
        }
        composable("session/{id}") { backStackEntry ->
            val id = backStackEntry.arguments?.getString("id")?.toLongOrNull() ?: return@composable
            val swa = sessions.find { it.session.id == id }
            if (swa != null) SessionDetailScreen(swa = swa, viewModel = viewModel,
                onBack = { navController.popBackStack() })
        }
        composable("chart") {
            ProgressChartScreen(sessions = sessions, viewModel = viewModel,
                onBack = { navController.popBackStack() })
        }
    }
}
EOF

echo ""
echo "✅ All files created successfully!"
echo ""
echo "Next steps:"
echo "  1. Run: sudo apt-get update && sudo apt-get install -y openjdk-17-jdk wget unzip"
echo "  2. Run: wget https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip"
echo "  3. Run: unzip commandlinetools-linux-11076708_latest.zip -d android-sdk"
echo "  4. Run: mkdir -p android-sdk/cmdline-tools/latest && mv android-sdk/cmdline-tools/bin android-sdk/cmdline-tools/lib android-sdk/cmdline-tools/latest/ 2>/dev/null; true"
echo "  5. Run: export ANDROID_HOME=\$HOME/android-sdk && export PATH=\$PATH:\$ANDROID_HOME/cmdline-tools/latest/bin"
echo "  6. Run: yes | sdkmanager --licenses && sdkmanager 'platforms;android-35' 'build-tools;35.0.0'"
echo "  7. Run: export ANDROID_HOME=\$HOME/android-sdk && ./gradlew assembleDebug"
