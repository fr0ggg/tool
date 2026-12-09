-- CERCHIETTO (stella Q, summon): con le orecchie da gatto arriva la tua banda di gatti, come sempre. Ogni
-- tanto un gatto si siede accanto al nemico e comincia a FARE LA PASTA con le zampette davanti, "PRRR...
-- PRRR...": il terreno sotto di lui diventa morbido come un cuscino rosa e ci restano le impronte (il cerchio
-- e' l'avviso). Quando il cuscino e' pronto, dal cielo scende una ZAMPA GIGANTE coi polpastrelli rosa:
-- "PAT!". Il gatto si lecca soddisfatto: "MRRAU.".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 160, 190)
	local FUR = Color3.fromRGB(40, 38, 45)

	local function knead(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		if (rec.kneadAt or 0) > G.now() then
			return false
		end
		rec.kneadAt = G.now() + 3.2
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or FUR
		local cP = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		S.hold(me, 2.6)
		local from = me.pos
		local seat = S.ground(P - d * 4.5)
		S.anim(0.25, function(a)
			if me.alive then
				me.pos = from:Lerp(seat, a)
				me.facing = d
			end
		end)
		local L = 2.7
		local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 7.6, 7.6), color = cP, mat = "Fabric", cf = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2), life = L })
		S.warn(P, 3.8, 1.35, c)
		S.say(me.model, "PRRR... PRRR...", cP, 1.1)
		local n = 0
		S.anim(1.1, function(a)
			local sq = 0.6 + math.abs(math.sin(a * math.pi * 6)) * 0.5
			pad.Size = Vector3.new(sq, 7.6, 7.6)
			local want = math.floor(a * 6)
			while n < want do
				n = n + 1
				local leg = (n % 2 == 0) and "LegFL" or "LegFR"
				local other = (n % 2 == 0) and "LegFR" or "LegFL"
				if me.model and me.model.Parent then
					S.pose(me.model, leg, CFrame.Angles(-0.8, 0, 0), 0.08)
					S.pose(me.model, other, CFrame.new(), 0.08)
				end
				if n <= 4 then
					local ang = n * 1.6
					S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1.2, 1.2), color = cF, cf = CFrame.new(P + UP * 0.45 + side * math.cos(ang) * 2 + d * math.sin(ang) * 2) * CFrame.Angles(0, 0, math.pi / 2), life = L - 0.4 })
				end
			end
		end)
		local arm = S.part({ shape = "Cylinder", size = Vector3.new(8, 3.6, 3.6), color = cF, mat = "Fabric", life = L })
		local palm = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cP, life = L })
		local beans = {}
		for i = 1, 4 do
			beans[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = cP, life = L })
		end
		local st = { y = 16 }
		S.loop(function(dt, tt)
			if not arm.Parent then
				return false
			end
			local base = P + UP * st.y
			arm.CFrame = CFrame.new(base + UP * 4.3) * CFrame.Angles(0, 0, math.pi / 2)
			palm.CFrame = CFrame.new(base + UP * 0.2 - d * 0.4)
			for i = 1, 4 do
				local x = (i - 2.5) * 0.95
				beans[i].CFrame = CFrame.new(base + side * x + d * (1.3 - math.abs(x) * 0.25) - UP * 0.3)
			end
			return me.alive
		end, L)
		S.seq({
			{ 1.1, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "LegFL", CFrame.new(), 0.1)
					S.pose(me.model, "LegFR", CFrame.new(), 0.1)
				end
				S.anim(0.25, function(a)
					st.y = 16 - 14.2 * a * a
				end)
			end },
			{ 1.35, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PAT!", c = cP, size = 1.3 })
				S.fx("thud", { pos = P, r = 3.8 })
				S.hit(me, P, 3.8, 9 * k, { knock = 8, stun = 0.8, fx = item.fx, bag = rec })
			end },
			{ 1.7, function()
				S.anim(0.4, function(a)
					st.y = 1.8 + 14 * a
				end)
				S.fade(pad, 0.5)
				S.say(me.model, "MRRAU.", cF, 0.7)
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.Angles(0, 0.6, 0), 0.2)
				end
			end },
			{ 2.2, function()
				S.fade(arm, 0.3)
				S.fade(palm, 0.3)
				for i = 1, 4 do
					S.fade(beans[i], 0.3)
				end
				if me.model and me.model.Parent then
					S.pose(me.model, "Tail", CFrame.new(), 0.2)
				end
				S.release(me)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return knead(me, t, rec)
				end,
			}
		end,
	}
end
