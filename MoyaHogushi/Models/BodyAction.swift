import Foundation

/// 「考えるのをやめて、からだを1つ動かす」ための小さな行動。
///
/// もやほぐしの4ステップは最後まで頭の中で終わる。とくに「変えられない」を選んだときは
/// 決める一歩すら無いまま閉じることになる。反すう(同じことを何度も考え直すこと)は
/// 考え続けるほど強まるので、最後に身体側で打ち切る手を1つだけ渡す。
///
/// 中身は一般に知られている心理学・生理学の知見をもとに自分の言葉で書き起こしたもので、
/// 特定の書籍の文章や構成は引いていない。効能をうたう表現は避け、医療の代わりにはしない。
struct BodyAction: Identifiable, Equatable {
    /// 記録とイベントに残す安定したID。表示文を書き換えても、過去の記録が指す行動は変わらない。
    let id: String
    /// 目安の所要時間(分)。短いほど「いますぐできる」側。
    let minutes: Int
    /// 相性のよい感情(`Emotion.rawValue`)。空なら何にでも合う。
    let emotions: Set<String>
    /// 出してよい時間帯。nil ならいつでも。深夜に「外を歩く」を勧めないための制約。
    let daypart: Daypart?
    /// 開発言語(日本語)のフォールバック。Localizable.strings が引けないときの保険。
    private let jaTitle: String
    private let jaDetail: String

    var title: String {
        NSLocalizedString("body.\(id).title", value: jaTitle, comment: "Body action title")
    }

    var detail: String {
        NSLocalizedString("body.\(id).detail", value: jaDetail, comment: "Body action detail")
    }

    enum Daypart {
        /// 外が明るいあいだ。外に出る・光を浴びる系に使う。
        case daylight
        /// 午後。短い仮眠は夜に勧めない(その日の眠りを削るため)。
        case afternoon
        /// 夜。寝支度を促すものに使う。
        case night

        func contains(hour: Int) -> Bool {
            switch self {
            case .daylight: return (6...17).contains(hour)
            case .afternoon: return (12...16).contains(hour)
            case .night: return hour >= 20 || hour <= 3
            }
        }
    }

    private init(
        _ id: String,
        _ jaTitle: String,
        _ jaDetail: String,
        minutes: Int,
        emotions: Set<String> = [],
        daypart: Daypart? = nil
    ) {
        self.id = id
        self.jaTitle = jaTitle
        self.jaDetail = jaDetail
        self.minutes = minutes
        self.emotions = emotions
        self.daypart = daypart
    }

    // MARK: - 一覧

    static let all: [BodyAction] = [
        BodyAction(
            "water", "コップ1杯の水を飲む",
            "一息に飲まなくていい。口に入れるだけで、考えごとが一度途切れる。",
            minutes: 1, emotions: [Emotion.tired.rawValue, Emotion.irritated.rawValue, Emotion.impatient.rawValue]
        ),
        BodyAction(
            "breathe", "4秒吸って、8秒かけて吐く",
            "3回でいい。吐くほうを長くすると、体は静まる側に傾く。",
            minutes: 1, emotions: [Emotion.anxious.rawValue, Emotion.impatient.rawValue, Emotion.irritated.rawValue]
        ),
        BodyAction(
            "walk", "5分だけ外を歩く",
            "行き先は決めなくていい。足を動かしているあいだは、同じ考えが回りにくい。",
            minutes: 5,
            emotions: [Emotion.anxious.rawValue, Emotion.sad.rawValue, Emotion.empty.rawValue, Emotion.unclear.rawValue],
            daypart: .daylight
        ),
        BodyAction(
            "stretch", "立って、30秒伸びをする",
            "肩と背中をほどく。座り続けた体は、それだけでこわばっている。",
            minutes: 1, emotions: [Emotion.tired.rawValue, Emotion.irritated.rawValue]
        ),
        BodyAction(
            "coldwater", "手か顔を冷たい水で洗う",
            "冷たさが入ると、立ち上がった気持ちが少し下りてくる。",
            minutes: 1, emotions: [Emotion.irritated.rawValue, Emotion.impatient.rawValue, Emotion.anxious.rawValue]
        ),
        BodyAction(
            "leave", "その場をいったん離れる",
            "別の部屋でも、廊下でもいい。同じ景色のままだと、同じ考えに戻りやすい。",
            minutes: 2, emotions: [Emotion.irritated.rawValue, Emotion.jealous.rawValue]
        ),
        BodyAction(
            "sunlight", "日の光を5分浴びる",
            "窓際でもいい。明るさを浴びておくと、夜の眠りまで含めて整いやすい。",
            minutes: 5,
            emotions: [Emotion.sad.rawValue, Emotion.empty.rawValue, Emotion.tired.rawValue],
            daypart: .daylight
        ),
        BodyAction(
            "window", "窓を開けて、外の空気を吸う",
            "1分でいい。部屋の空気が変わると、頭も少し入れ替わる。",
            minutes: 1
        ),
        BodyAction(
            "green", "緑か空を、しばらく眺める",
            "近くの植物でも、窓の外でもいい。遠くを見ると目も頭もゆるむ。",
            minutes: 2,
            emotions: [Emotion.anxious.rawValue, Emotion.tired.rawValue, Emotion.empty.rawValue],
            daypart: .daylight
        ),
        BodyAction(
            "nap", "15分だけ目を閉じる",
            "眠らなくていい。短く止めるほうが、長く休むより後に残らない。",
            minutes: 15,
            emotions: [Emotion.tired.rawValue, Emotion.unclear.rawValue],
            daypart: .afternoon
        ),
        BodyAction(
            "tidy", "1か所だけ片づける",
            "机でも、流しでもいい。手が動き出すと、気持ちは後からついてくる。",
            minutes: 3,
            emotions: [Emotion.empty.rawValue, Emotion.impatient.rawValue, Emotion.unclear.rawValue]
        ),
        BodyAction(
            "message", "誰かに一言だけ送る",
            "用件がなくていい。返事も待たなくていい。",
            minutes: 2, emotions: [Emotion.lonely.rawValue, Emotion.sad.rawValue]
        ),
        BodyAction(
            "standtall", "背筋を伸ばして、上を向く",
            "10秒でいい。うつむいた姿勢のままだと、気持ちも下を向きやすい。",
            minutes: 1,
            emotions: [Emotion.sad.rawValue, Emotion.ashamed.rawValue, Emotion.empty.rawValue]
        ),
        BodyAction(
            "screendown", "画面を伏せて3分おく",
            "通知の来ない時間を、自分で3分だけ作る。",
            minutes: 3,
            emotions: [Emotion.impatient.rawValue, Emotion.anxious.rawValue, Emotion.jealous.rawValue]
        ),
        BodyAction(
            "count", "6つ数えてから動く",
            "強い気持ちは、長くは立っていられない。数え終わるころには少し下りている。",
            minutes: 1, emotions: [Emotion.irritated.rawValue]
        ),
        BodyAction(
            "warmdrink", "温かい飲みものを手に持つ",
            "中身より、手のひらが温まることのほうが効く。",
            minutes: 3,
            emotions: [Emotion.lonely.rawValue, Emotion.anxious.rawValue, Emotion.sad.rawValue]
        ),
        BodyAction(
            "shower", "シャワーを浴びる",
            "考えごとをいったん水に流す。夜なら、そのまま寝支度へ。",
            minutes: 10,
            emotions: [Emotion.tired.rawValue, Emotion.empty.rawValue, Emotion.ashamed.rawValue]
        ),
        BodyAction(
            "bedtime", "今日はもう、寝支度を始める",
            "眠りが足りない日は、悩みが大きく見える。今日はここで切り上げていい。",
            minutes: 10,
            emotions: [Emotion.tired.rawValue, Emotion.anxious.rawValue, Emotion.unclear.rawValue],
            daypart: .night
        ),
        BodyAction(
            "music", "好きな曲を1曲かける",
            "歌わなくていい。音が入ると、頭の中の声が小さくなる。",
            minutes: 4,
            emotions: [Emotion.sad.rawValue, Emotion.empty.rawValue, Emotion.lonely.rawValue]
        ),
        BodyAction(
            "scribble", "紙に殴り書きして、閉じる",
            "アプリの外にもう一度だけ吐き出して、そのまま閉じてしまう。",
            minutes: 3,
            emotions: [Emotion.anxious.rawValue, Emotion.unclear.rawValue, Emotion.jealous.rawValue]
        ),
        BodyAction(
            "ground", "足の裏が床に触れているのを感じる",
            "30秒。いま触れているものに注意を戻すと、先のことから離れやすい。",
            minutes: 1, emotions: [Emotion.anxious.rawValue, Emotion.impatient.rawValue]
        ),
    ]

    static func find(_ id: String) -> BodyAction? {
        all.first { $0.id == id }
    }

    // MARK: - 選ぶ

    /// 書いた内容に合う行動を1つ返す。
    ///
    /// - Parameters:
    ///   - entry: 直前に書いた記録。選ぶのに使うのは感情と濃さだけで、本文は見ない。
    ///   - date: 時間帯の判定に使う。
    ///   - excluding: 「別のを見る」で既に出したID。出し尽くしたら制限を解いて選び直す。
    static func suggest(
        for entry: MoyaEntry,
        at date: Date = Date(),
        calendar: Calendar = .current,
        excluding seen: Set<String> = []
    ) -> BodyAction? {
        let hour = calendar.component(.hour, from: date)
        let fitsNow = all.filter { $0.daypart?.contains(hour: hour) ?? true }
        guard !fitsNow.isEmpty else { return all.randomElement() }

        let fresh = fitsNow.filter { !seen.contains($0.id) }
        let pool = fresh.isEmpty ? fitsNow : fresh

        let scored = pool.map { ($0, score($0, for: entry)) }
        guard let best = scored.map(\.1).max() else { return pool.randomElement() }
        return scored.filter { $0.1 == best }.map(\.0).randomElement()
    }

    /// 感情が合えば高く、どこにでも合うものは中くらい。濃さで所要時間の長短を少しだけ寄せる。
    ///
    /// 感情は必須ではない(ステップ2は何も選ばずに進める)。選ばれていないときに
    /// 感情で点を付けると「どれにでも合う」1つだけが毎回勝ってしまうので、その場合は
    /// 感情の加点そのものを行わず、全部を横並びにして濃さだけで寄せる。
    private static func score(_ action: BodyAction, for entry: MoyaEntry) -> Int {
        var score = 0
        let picked = Set(entry.emotions)
        if !picked.isEmpty {
            if !action.emotions.isDisjoint(with: picked) {
                score += 3
            } else if action.emotions.isEmpty {
                score += 1
            }
        }
        // 濃いときは体を大きく動かすほうへ、薄いときは1分で済むほうへ。
        if entry.intensity >= 8, action.minutes >= 3 { score += 1 }
        if entry.intensity <= 3, action.minutes <= 2 { score += 1 }
        return score
    }
}
