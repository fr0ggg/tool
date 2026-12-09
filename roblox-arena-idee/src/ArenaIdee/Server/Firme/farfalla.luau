-- FARFALLA (stella D, summon): lo sciame normale resta. Ogni tanto una farfalla si ferma a mezz'aria davanti al
-- nemico, sbatte le ali "FRRR FRRR" e srotola la sua PROBOSCIDE arricciata, proprio come una trombetta
-- srotolabile della festa: "PIIIII!" (il cerchio e' l'avviso). La punta arriva dritta sul naso del nemico,
-- "BOOP!", e lo spinge indietro in una pioggia di polverina colorata. Poi la proboscide si riarrotola, "ZIP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PINK = Color3.fromRGB(255, 140, 210)
	local NS = 10
	local RAINBOW = {
		Color3.fromRGB(255, 80, 80), Color3.fromRGB(255, 170, 60), Color3.fromRGB(255, 240, 80),
		Color3.fromRGB(90, 220, 110), Color3.fromRGB(80, 170, 255), Color3.fromRGB(170, 100, 255),
	}

	local function boop(me, t, rec)
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or PINK)
		local cT = item.colors[2] or Color3.fromRGB(40, 40, 50)
		S.hold(me, 2.8)
		me.hover = 6
		S.say(me.model, "FRRR FRRR", c, 0.8)
		local last = -1
		S.anim(2.4, function(a)
			local idx = math.floor(a * 16)
			if idx ~= last and me.model then
				last = idx
				local flip = (idx % 2 == 0) and 1 or -1
				S.pose(me.model, "WingL", CFrame.Angles(0, 0, 0.9 * flip), 0.07)
				S.pose(me.model, "WingR", CFrame.Angles(0, 0, -0.9 * flip), 0.07)
			end
		end)
		local T = G.pos(t) + UP * 1.5
		local P = S.ground(G.pos(t))
		local rods = {}
		for i = 1, NS do
			rods[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.3, 0.3), color = cT, life = 2.7 })
		end
		local tip = S.part({ shape = "Ball", size = Vector3.new(0.7, 0.7, 0.7), color = c, neon = true, life = 2.7 })
		-- curl: 1 = tutta arrotolata, 0 = dritta fino al naso
		local st = { curl = 1 }
		S.loop(function(dt, tt)
			if not (tip.Parent and me.alive and S.alive(rec)) then
				return false
			end
			local M = me.pos + UP * 1
			local fwd = G.flatDir(M, T)
			if fwd.Magnitude < 0.1 then
				fwd = Vector3.new(0, 0, -1)
			end
			local pts = {}
			for j = 0, NS do
				local th = j * 0.95
				local r = 1.1 * (1 - j / (NS + 3))
				local coil = M + fwd * (r * math.sin(th)) - UP * (r * (1 - math.cos(th)) + 0.2)
				local straight = M:Lerp(T, j / NS)
				pts[j] = coil:Lerp(straight, 1 - st.curl)
			end
			for i = 1, NS do
				local a, b = pts[i - 1], pts[i]
				local len = math.max(0.1, (b - a).Magnitude)
				rods[i].Size = Vector3.new(len, 0.3, 0.3)
				rods[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
			end
			tip.CFrame = CFrame.new(pts[NS])
			return true
		end, 2.7)
		S.warn(P, 3.5, 0.9, c)
		S.seq({
			{ 0.55, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", me.pos + UP * 4, { tx = "PIIIII!", c = c, size = 1 })
				S.anim(0.35, function(a)
					st.curl = 1 - S.ease.out(a)
				end)
			end },
			{ 0.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", T + UP * 3, { tx = "BOOP!", c = RAINBOW[3], size = 1.3 })
				S.show("sparkle", T, { c = c, n = 12 })
				for i = 1, 6 do
					local g = S.part({ size = Vector3.new(0.35, 0.35, 0.35), shape = "Ball", color = RAINBOW[i], neon = true, life = 1.2 })
					local a = i * 1.05
					S.fly(g, T, P + Vector3.new(math.cos(a), 0.3, math.sin(a)) * 2.5, 0.6, 2)
				end
				local _, list = S.hit(me, P, 3.5, 9 * k, { knock = 24, up = 5, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "charm", 1.0, 1, me)
				end
			end },
			{ 1.5, function()
				S.say(me.model, "ZIP!", c, 0.5)
				S.anim(0.3, function(a)
					st.curl = S.ease.back(a)
				end)
			end },
			{ 2.2, function()
				S.fade(tip, 0.3)
				for i = 1, NS do
					S.fade(rods[i], 0.3)
				end
			end },
		})
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 22,
				pause = 2.8,
				fn = function(me, t)
					if not (S.alive(rec) and t and t.alive) or (rec.boopUntil and G.now() < rec.boopUntil) then
						return false
					end
					rec.boopUntil = G.now() + 6
					boop(me, t, rec)
					return true
				end,
			}
		end,
	}
end
