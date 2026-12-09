-- OCA (stella F, evocazione): l'oca morde come sempre, ma ogni tanto abbassa il collo rasoterra, apre le
-- ali e soffia "SSSSH!" fissando un nemico: davanti a lei si accende una striscia bianca (l'avviso). Poi
-- parte starnazzando "QUAAA-QUAAA!" ad ali spalancate e travolge chi sta sulla striscia. Chi viene preso
-- si becca tre pizzicotti di fila sul sedere ("PIC! PIC! PIC!") e scappa saltellando in avanti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 245)
	local ORANGE = Color3.fromRGB(255, 150, 40)

	local function pecks(me, t, rec, dir, k)
		local item = rec.item
		S.show("glyphs", t, { tx = "!", c = ORANGE, n = 3, mode = "rise", dur = 0.5 })
		for i = 1, 3 do
			G.after(0.5 + (i - 1) * 0.3, function()
				if not (S.alive(rec) and me.alive and t.alive) then
					return
				end
				local tp = G.pos(t)
				me.pos = S.ground(tp - dir * 2.5)
				if me.model then
					S.pose(me.model, "Head", CFrame.Angles(math.rad(50), 0, 0), 0.08)
					G.after(0.12, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "Head", CFrame.new(), 0.1)
						end
					end, "oca becco")
				end
				S.show("label", tp + UP * (3 + i * 0.5), { tx = "PIC!", c = ORANGE, size = 0.7 + i * 0.15 })
				S.hitOne(me, t, 2 * k, { knock = 18, up = 14, fx = (i == 3) and item.fx or nil, bag = rec })
				if i == 3 then
					S.say(tp + UP * 3, "AHIO!", WHITE, 0.8)
				end
			end, "oca pizzico")
		end
	end

	local function charge(me, t, rec)
		local item = rec.item
		if not (S.alive(rec) and me.alive and me.model and t and t.alive) then
			return false
		end
		local k = S.mul(item)
		local from = S.ground(me.pos)
		local dir = G.flatDir(from, G.pos(t))
		if dir.Magnitude < 0.01 then
			return false
		end
		local L = math.clamp((G.pos(t) - from).Magnitude + 5, 8, 24)
		local to = S.ground(from + dir * L)
		S.hold(me, 1.6)
		me.facing = dir
		local m = me.model
		S.pose(m, "Head", CFrame.Angles(math.rad(65), 0, 0), 0.25)
		S.pose(m, "WingL", CFrame.Angles(0, 0, math.rad(75)), 0.2)
		S.pose(m, "WingR", CFrame.Angles(0, 0, math.rad(-75)), 0.2)
		S.say(m, "SSSSSH!", WHITE, 0.7)
		local strip = S.part({ size = Vector3.new(3, 0.15, L), cf = S.face((from + to) / 2 + UP * 0.1, dir), color = WHITE, neon = true, transp = 0.45, life = 1.4 })
		S.fade(strip, 1.3)
		S.warn(to, 3, 0.7, WHITE)
		local seen = {}
		S.seq({ { 0.7, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(m, "QUAAA-QUAAA!", ORANGE, 0.8)
			local last = from
			S.anim(0.45, function(a)
				if not me.alive then
					return
				end
				local p = from:Lerp(to, a)
				me.pos = S.ground(p)
				me.hover = math.sin(a * math.pi) * 1.2
				local hits = S.sweep(me, last, p, 2.4, 6 * k, { knock = 26, bag = rec }, seen)
				for i = 1, #hits do
					pecks(me, hits[i], rec, dir, k)
				end
				last = p
			end, function()
				me.hover = 0
				S.fx("poof", { pos = to + UP, r = 2, c = WHITE })
				if m.Parent then
					S.pose(m, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.2)
					S.pose(m, "WingL", CFrame.new(), 0.3)
					S.pose(m, "WingR", CFrame.new(), 0.3)
				end
			end)
		end } })
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 5, range = 20, pause = 1.4, next = G.now() + 0.4, fn = function(me, target)
				return charge(me, target, rec)
			end }
		end,
	}
end
