-- CILINDRO (stella L, summon): dal cilindro saltano fuori i conigli e mordicchiano come sempre. Ogni tanto
-- un coniglio si ferma, ai suoi piedi spunta un cilindretto e lui ne tira fuori la catena INFINITA di
-- fazzoletti colorati annodati: "E UNO... E DUE... E TRE...". La catena vola dal nemico e gli gira attorno
-- (il cerchio e' l'avviso), poi si stringe come un lazo, "PRESO!", e lo tira su in aria: "TA-DAAAN!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local N = 8
	local HANKY = {
		Color3.fromRGB(255, 70, 70), Color3.fromRGB(255, 170, 40), Color3.fromRGB(255, 230, 60), Color3.fromRGB(90, 210, 100),
		Color3.fromRGB(70, 160, 255), Color3.fromRGB(170, 100, 255), Color3.fromRGB(255, 110, 190), Color3.fromRGB(240, 240, 240),
	}

	local function trick(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		if G.now() < (rec.fazzT or 0) then
			return false
		end
		rec.fazzT = G.now() + 3.4
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or HANKY[7])
		S.hold(me, 3)
		local M = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local Hp = M + side * 1.8 + d * 0.5
		local hat = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 1.6, 1.6), color = BLACK, life = 3.2, cf = CFrame.new(Hp + UP * 0.9) * CFrame.Angles(0, 0, math.pi / 2) })
		local brim = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 2.6, 2.6), color = BLACK, life = 3.2, cf = CFrame.new(Hp + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
		local top = Hp + UP * 1.9
		local hk = {}
		for i = 1, N do
			hk[i] = S.part({ size = Vector3.new(1.1, 1.1, 0.1), color = HANKY[i], mat = "Fabric", life = 3.2, transp = 1 })
		end
		local st = { s = 0, r = 4, lift = 0 }
		-- il percorso: un arco dal cappello al nemico, poi un giro attorno a lui
		local function path(s)
			if s <= 0.45 then
				local a = s / 0.45
				local to = P + side * st.r + UP * 2
				return top:Lerp(to, a) + UP * (6 * 4 * a * (1 - a))
			end
			local a = (s - 0.45) / 0.55
			local ang = a * math.pi * 2 * 0.95
			local v = side * math.cos(ang) + d * math.sin(ang)
			return P + v * st.r + UP * (2 + st.lift)
		end
		S.loop(function(dt, tt)
			if not hk[1].Parent then
				return false
			end
			for i = 1, N do
				local s = st.s - (i - 1) * 0.07
				if s <= 0 then
					hk[i].Transparency = 1
				else
					hk[i].Transparency = 0
					local p = path(math.min(1, s))
					local q = path(math.min(1, s + 0.02))
					if (q - p).Magnitude < 0.01 then
						q = p + d
					end
					hk[i].CFrame = CFrame.lookAt(p, q) * CFrame.Angles(0, 0, math.sin(tt * 12 + i) * 0.5)
				end
			end
			return S.alive(rec)
		end, 3.2)
		S.say(model, "E UNO... E DUE... E TRE...", c, 1)
		S.show("sparkle", top, { c = c, n = 8 })
		S.warn(P, 4, 1.5, c)
		S.anim(1.2, function(a)
			st.s = (1 + (N - 1) * 0.07) * a
		end)
		S.seq({
			{ 1.25, function()
				S.anim(0.25, function(a)
					st.r = 4 - 2.8 * a
				end)
			end },
			{ 1.5, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRESO!", c = c, size = 1.1 })
				S.hit(me, P, 4, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = rec })
				S.warn(P, 3.5, 0.7, c)
			end },
			{ 1.9, function()
				S.anim(0.4, function(a)
					st.lift = 7 * S.ease.out(a)
				end)
			end },
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.show("label", P + UP * 9, { tx = "TA-DAAAN!", c = Color3.fromRGB(255, 230, 90), size = 1.4 })
				S.show("confetti", P + UP * 5, { c = HANKY[1], c2 = HANKY[5], n = 16 })
				S.hit(me, P, 3.5, 6 * k, { knock = 6, up = 24, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				for i = 1, N do
					S.fade(hk[i], 0.5)
				end
				S.fade(hat, 0.4)
				S.fade(brim, 0.4)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 8, range = 30, pause = 2.8, next = G.now() + 0.5, fn = function(me, t)
				return trick(me, t, rec)
			end }
		end,
	}
end
