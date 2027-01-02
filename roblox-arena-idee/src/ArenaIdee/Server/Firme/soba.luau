-- SOBA (stella S, move): lanci lo spaghetto di grano saraceno e ti tiri via come sempre. In piu' dal cielo
-- cade una SOBA lunghissima che si stende a serpentina sotto il nemico, con una ciotola che galleggia in
-- fondo: "PRONTI...". Poi "SLUUURP!": la ciotola la risucchia tutta d'un fiato e lo spaghetto corre via
-- lungo la sua strada come una frusta, travolgendo chi ci sta sopra. Alla fine la ciotola: "BUONISSIMA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOBA = Color3.fromRGB(150, 110, 75)
	local BOWL = Color3.fromRGB(120, 40, 35)
	local BROTH = Color3.fromRGB(110, 70, 40)
	local N = 12

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cS = item.colors[1] or SOBA
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 210, 170))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local A, B = P - d * 9, P + d * 7
		local function path(t)
			return A:Lerp(B, t) + side * math.sin(t * math.pi * 3) * 1.6 + UP * 0.4
		end
		local L = 3.3
		local seg = {}
		for i = 1, N do
			seg[i] = S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.6, 0.6), color = cS, life = L })
		end
		local bowl = S.part({ shape = "Cylinder", size = Vector3.new(2, 4, 4), color = BOWL, life = L })
		local broth = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3.4, 3.4), color = BROTH, life = L })
		-- drop = quota della caduta, tail = punto da cui la soba e' gia' sparita, flick = coda che si alza
		local st = { drop = 10, tail = 0, flick = 0, hop = 0, spin = 0 }
		S.loop(function(dt, t)
			if not bowl.Parent then
				return false
			end
			for i = 1, N do
				local t0, t1 = (i - 1) / N, i / N
				if t1 <= st.tail then
					seg[i].Transparency = 1
				else
					seg[i].Transparency = 0
					t0 = math.max(t0, st.tail)
					local w0 = UP * (st.drop + math.sin(t * 6 + i) * 0.15)
					local w1 = w0
					if t0 == st.tail and st.tail > 0 then
						w0 = w0 + UP * st.flick
					end
					local p0, p1 = path(t0) + w0, path(t1) + w1
					local len = math.max(0.2, (p1 - p0).Magnitude + 0.3)
					seg[i].Size = Vector3.new(len, 0.6, 0.6)
					seg[i].CFrame = CFrame.lookAt((p0 + p1) / 2, p1) * CFrame.Angles(0, math.pi / 2, 0)
				end
			end
			local bp = B + d * 1.5 + UP * (2.2 + st.hop + math.sin(t * 3) * 0.2)
			local cf = CFrame.new(bp) * CFrame.Angles(0, st.spin, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bowl.CFrame = cf
			broth.CFrame = cf * CFrame.new(0.95, 0, 0)
			return u.alive
		end, L)
		S.anim(0.4, function(a)
			st.drop = 10 * (1 - S.ease.bounce(a))
		end)
		S.say(bowl, "SOBA LUNGHISSIMA!", cS, 0.7)
		S.seq({
			{ 0.45, function()
				S.say(bowl, "PRONTI...", c, 0.8)
				S.warn(P, 4, 1.05, c)
				S.warn(path(0.2), 2.5, 1.05, c)
				S.warn(path(0.85), 2.5, 1.05, c)
			end },
			{ 1.5, function()
				if not u.alive then
					return
				end
				S.show("label", B + UP * 6, { tx = "SLUUURP!", c = cS, size = 1.4 })
				local seen = {}
				local last = path(0)
				S.anim(0.6, function(a)
					st.tail = a
					st.flick = 2.5 * math.sin(a * math.pi * 6)
					local now = path(a) + UP * 0.6
					if u.alive then
						S.sweep(u, last, now, 2, 9 * k, { knock = 12, stun = 0.3, fx = item.fx, bag = bag }, seen)
					end
					last = now
				end)
			end },
			{ 2.15, function()
				S.anim(0.5, function(a)
					st.hop = 1.5 * math.sin(a * math.pi)
					st.spin = a * math.pi * 2
				end)
				S.say(bowl, "BUONISSIMA!", c, 0.8)
				S.show("sparkle", B + UP * 3, { c = c, n = 6 })
			end },
			{ 2.85, function()
				S.fade(bowl, 0.35)
				S.fade(broth, 0.35)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "soba")
		end,
	}
end
