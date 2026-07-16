//
//  ScenarioModel.swift
//  Attune_3
//

import Foundation

enum ResponsePattern: String {
    case fixing      = "fixing"
    case normalizing = "normalizing"
    case validating  = "validating"
    case dismissing  = "dismissing"
    case distracting = "distracting"
}

enum AlignmentLevel {
    case high, medium, low

    var label: String {
        switch self {
        case .high:   return "High Alignment"
        case .medium: return "Medium Alignment"
        case .low:    return "Low Alignment"
        }
    }
}

struct Response: Identifiable {
    let id             = UUID()
    let text           : String
    let alignmentLevel : AlignmentLevel
    let explanation    : String
    let pattern        : ResponsePattern
}

struct Scenario: Identifiable {
    let id        = UUID()
    let speaker   : String
    let prompt    : String
    let context   : String
    let responses : [Response]

    static let intensiveIndex = 4
}

struct ScenarioModel {
    static let all: [Scenario] = [

        // ── 1  GRIEF · high at position 3 ────────────────────────────────────
        Scenario(
            speaker: "A close friend says:",
            prompt: "\"I don't know how to keep going without her.\"",
            context: "They lost someone. There is nothing to fix. Only to be present.",
            responses: [
                Response(
                    text: "\"She would want you to be happy.\"",
                    alignmentLevel: .low,
                    explanation: "Invoking the person they lost to redirect their grief puts words in the deceased's mouth — and feels like you're closing the door on the pain before they're ready.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"Grief takes time. You'll get through this.\"",
                    alignmentLevel: .medium,
                    explanation: "Likely true, but offering timelines makes someone feel pressured to move on. It acknowledges without fully landing beside them.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"That kind of loss doesn't have a right way through it. I'm here with you.\"",
                    alignmentLevel: .high,
                    explanation: "You gave their grief permission to exist without a roadmap — and you stayed. No rushing, no fixing. That's everything.",
                    pattern: .validating
                ),
                Response(
                    text: "\"Let's get out of the house — it'll help to take your mind off things.\"",
                    alignmentLevel: .low,
                    explanation: "Reaching for distraction before they've been heard moves away from what they need. The pain needs space before it needs relief.",
                    pattern: .distracting
                ),
            ]
        ),

        // ── 2  SHAME / FAILURE · high at position 1 ──────────────────────────
        Scenario(
            speaker: "A colleague says:",
            prompt: "\"I completely bombed the presentation. I let everyone down.\"",
            context: "Shame thrives in silence. They need to feel seen, not reassured.",
            responses: [
                Response(
                    text: "\"That sounds really painful. Letting people down is one of the worst feelings.\"",
                    alignmentLevel: .high,
                    explanation: "You named the emotion accurately without trying to remove it. That validation alone can interrupt the shame spiral before it deepens.",
                    pattern: .validating
                ),
                Response(
                    text: "\"Don't be so hard on yourself — everyone has off days.\"",
                    alignmentLevel: .low,
                    explanation: "When someone feels shame, being told not to feel it usually intensifies it. This minimizes the experience rather than meeting it.",
                    pattern: .dismissing
                ),
                Response(
                    text: "\"What happened? What would you do differently next time?\"",
                    alignmentLevel: .medium,
                    explanation: "Problem-solving has its place, but arriving there before they've felt heard can feel cold — especially when shame is in the room.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"I'm sure no one even noticed — you always overthink these things.\"",
                    alignmentLevel: .low,
                    explanation: "Dismissing the reality of what happened adds invalidation on top of the shame they're already carrying. It makes them feel wrong for feeling it.",
                    pattern: .dismissing
                ),
            ]
        ),

        // ── 3  LONELINESS · high at position 4 ───────────────────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"I'm surrounded by people but I've never felt more alone.\"",
            context: "This is one of the most disorienting forms of loneliness. Logic won't touch it.",
            responses: [
                Response(
                    text: "\"You have so many people who care about you though.\"",
                    alignmentLevel: .low,
                    explanation: "Pointing to external evidence contradicts their inner experience — making them feel wrong for feeling what they feel.",
                    pattern: .dismissing
                ),
                Response(
                    text: "\"I've felt that way too. It's really hard.\"",
                    alignmentLevel: .medium,
                    explanation: "Sharing your experience shows empathy, but briefly centering yourself — even with good intent — shifts focus away from them.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"Maybe you just need to open up more — let people in.\"",
                    alignmentLevel: .low,
                    explanation: "Prescribing a fix implies they're doing something wrong. Loneliness this deep isn't usually about effort — it's about a disconnection they can't yet explain.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"That kind of loneliness is its own thing. Do you want to tell me more about it?\"",
                    alignmentLevel: .high,
                    explanation: "You distinguished their experience instead of flattening it, then opened a door without pushing through it. That's exactly the right move.",
                    pattern: .validating
                ),
            ]
        ),

        // ── 4  ANGER · high at position 2 ────────────────────────────────────
        Scenario(
            speaker: "A family member says:",
            prompt: "\"I'm so angry I can't even think straight. I just need to vent.\"",
            context: "They told you what they need. The only job is to let them have it.",
            responses: [
                Response(
                    text: "\"Try to calm down first — then we can talk properly.\"",
                    alignmentLevel: .low,
                    explanation: "They told you they need to vent. Asking them to calm down first closes the door they just tried to open.",
                    pattern: .dismissing
                ),
                Response(
                    text: "\"I'm listening. Let it out.\"",
                    alignmentLevel: .high,
                    explanation: "Four words that give full permission. You heard what they needed and created exactly the space they asked for. That's it.",
                    pattern: .validating
                ),
                Response(
                    text: "\"What happened? Who did this to you?\"",
                    alignmentLevel: .medium,
                    explanation: "You want to help, but jumping to the story before they've released the emotion skips what they actually asked for.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"Okay but try not to say anything you'll regret.\"",
                    alignmentLevel: .low,
                    explanation: "Adding a condition to being heard creates pressure right when they need the opposite. They asked for space — this adds a filter to it.",
                    pattern: .dismissing
                ),
            ]
        ),

        // ── 5  PANIC ATTACKS · high at position 4 (intensive) ────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"I've been having panic attacks again.\"",
            context: "They were brave to say this. Match that courage with presence, not advice.",
            responses: [
                Response(
                    text: "\"Just breathe and try to relax — it's all in your head.\"",
                    alignmentLevel: .low,
                    explanation: "\"It's all in your head\" and \"just relax\" are two of the most invalidating responses. Panic feels physiologically real — because it is.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"That sounds really scary. Have you spoken to a doctor about it?\"",
                    alignmentLevel: .medium,
                    explanation: "Naming the emotion is empathetic — but immediately pivoting to a referral moves away from the moment. They need presence before a plan.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"I went through something similar — it genuinely gets so much better.\"",
                    alignmentLevel: .low,
                    explanation: "Centering your own experience, even with good intent, shifts the weight of this moment away from them. They shared something vulnerable — it needs to land first.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"I'm really glad you told me. I'm here with you.\"",
                    alignmentLevel: .high,
                    explanation: "You affirmed their courage in sharing and offered presence without agenda. That's exactly what panic takes away — the feeling of being safe with another person.",
                    pattern: .validating
                ),
            ]
        ),

        // ── 6  IDENTITY LOSS · high at position 1 ────────────────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"Since I stopped working, I don't know who I am anymore.\"",
            context: "Identity loss is disorienting and rarely talked about. This is a moment of real vulnerability.",
            responses: [
                Response(
                    text: "\"Losing that sense of self is really destabilizing. What does it feel like day to day?\"",
                    alignmentLevel: .high,
                    explanation: "You named the experience precisely and invited them to go deeper. That's how someone starts to feel truly understood — not managed.",
                    pattern: .validating
                ),
                Response(
                    text: "\"You're so much more than your job! Enjoy the freedom while it lasts.\"",
                    alignmentLevel: .low,
                    explanation: "Telling someone they're \"more than\" something they're grieving doesn't make the grief disappear — it signals that you'd rather skip past it.",
                    pattern: .dismissing
                ),
                Response(
                    text: "\"A lot of people feel lost between jobs — it passes.\"",
                    alignmentLevel: .low,
                    explanation: "Normalizing this as ordinary reduces the weight of what they're carrying. Their experience deserves more room than a statistic gives it.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"Maybe this is a chance to rediscover what you really want.\"",
                    alignmentLevel: .medium,
                    explanation: "Reframing can be useful eventually — but offered too early it can feel like you're not willing to sit with the loss alongside them.",
                    pattern: .fixing
                ),
            ]
        ),

        // ── 7  RELATIONSHIP CONFLICT · high at position 3 ────────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"We had a huge fight. I said things I can't take back.\"",
            context: "Guilt and regret are present. They need space to process, not a verdict.",
            responses: [
                Response(
                    text: "\"What did you say? Do you think you were in the wrong?\"",
                    alignmentLevel: .low,
                    explanation: "Interrogating them puts you in the role of judge. They're already judging themselves — they need a witness, not another critic.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"Every couple fights. You'll work it out — you always do.\"",
                    alignmentLevel: .medium,
                    explanation: "Optimism without acknowledgment can feel like you're rushing past the weight of what actually happened between them.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"That guilt of saying something you can't unsay — that's a really heavy feeling. How are you doing right now?\"",
                    alignmentLevel: .high,
                    explanation: "You named the specific emotional weight — guilt — then checked in on the present moment. Precise, grounded support. Not generic, not rushed.",
                    pattern: .validating
                ),
                Response(
                    text: "\"You should call them right now and apologize before it gets worse.\"",
                    alignmentLevel: .low,
                    explanation: "Rushing them to action skips the processing they need first. Unprocessed guilt leads to apologies that don't land — they need to feel it before they act.",
                    pattern: .fixing
                ),
            ]
        ),

        // ── 8  CHRONIC ILLNESS · high at position 2 ──────────────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"Nobody understands what it's like to be in pain every single day.\"",
            context: "Chronic pain is exhausting and isolating. Being believed matters more than being helped.",
            responses: [
                Response(
                    text: "\"Have you tried yoga or cutting out certain foods? It's worked for people.\"",
                    alignmentLevel: .low,
                    explanation: "Offering unsolicited solutions implies they haven't already tried everything. They have. This is one of the most common and most painful responses they receive.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"You're right — I don't fully understand. But I want to. What's the hardest part?\"",
                    alignmentLevel: .high,
                    explanation: "You didn't pretend to understand. You acknowledged the gap honestly, then chose to close it. That's rare — and deeply connecting.",
                    pattern: .validating
                ),
                Response(
                    text: "\"I can only imagine how exhausting that must be.\"",
                    alignmentLevel: .medium,
                    explanation: "Honest and kind — but stopping there leaves a small distance between you. It acknowledges without fully stepping toward them.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"At least you have good days too, right? That must help.\"",
                    alignmentLevel: .low,
                    explanation: "Reaching for a silver lining when someone describes ongoing pain minimizes the cumulative weight of what they carry every single day.",
                    pattern: .dismissing
                ),
            ]
        ),

        // ── 9  CAREGIVER FATIGUE · high at position 4 ────────────────────────
        Scenario(
            speaker: "A sibling says:",
            prompt: "\"I've been taking care of everyone for so long. I don't even know what I need anymore.\"",
            context: "Giving until empty is a specific kind of depletion. They need to be cared for — right now.",
            responses: [
                Response(
                    text: "\"You're so strong. Everyone relies on you because you handle things so well.\"",
                    alignmentLevel: .low,
                    explanation: "Praising their strength reinforces the exact role that's depleting them. It signals that you see the caretaker — not the person underneath who is exhausted.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"You really need to start setting boundaries and saying no more often.\"",
                    alignmentLevel: .low,
                    explanation: "They know. Prescribing a fix adds a task to someone already running on empty. They need to be received right now — not advised.",
                    pattern: .fixing
                ),
                Response(
                    text: "\"That sounds really draining. When was the last time someone actually checked in on you?\"",
                    alignmentLevel: .medium,
                    explanation: "You turned attention back to them — which is right. But the framing still stays slightly external to the core of what they shared.",
                    pattern: .validating
                ),
                Response(
                    text: "\"You've been carrying so much. Right now, I'm asking — what do you actually need?\"",
                    alignmentLevel: .high,
                    explanation: "You acknowledged the weight first, then did the one thing nobody does: you asked. Directly. Without filling the silence. That's what real care looks like.",
                    pattern: .validating
                ),
            ]
        ),

        // ── 10  EXISTENTIAL DREAD · high at position 1 ───────────────────────
        Scenario(
            speaker: "A friend says:",
            prompt: "\"Sometimes I wonder what the point of any of it is.\"",
            context: "This may be philosophical, or it may be something deeper. Hold space before assuming.",
            responses: [
                Response(
                    text: "\"That sounds like a heavy place to be sitting in. Do you want to talk about what's bringing it up?\"",
                    alignmentLevel: .high,
                    explanation: "You took it seriously without overreacting. You made space for it to be philosophical or something more — and let them lead. That's exactly right.",
                    pattern: .validating
                ),
                Response(
                    text: "\"Don't say that — you have so much to live for.\"",
                    alignmentLevel: .low,
                    explanation: "Reacting with alarm shuts the conversation down immediately. They may have needed to say this out loud for a long time. This closes the door.",
                    pattern: .dismissing
                ),
                Response(
                    text: "\"I think everyone feels that way sometimes — it's totally normal.\"",
                    alignmentLevel: .medium,
                    explanation: "Normalizing reduces isolation, but it can flatten a statement that might carry more weight than it appears to on the surface.",
                    pattern: .normalizing
                ),
                Response(
                    text: "\"You should try meditation or journaling — it really helps with that kind of thinking.\"",
                    alignmentLevel: .low,
                    explanation: "Jumping to solutions when someone shares something existential closes off the depth of the moment before it's even been honored.",
                    pattern: .fixing
                ),
            ]
        ),

    ]
}
