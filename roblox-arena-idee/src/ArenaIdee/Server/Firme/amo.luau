-- AMO (stella I, lancio): gli ami affilati che si piantano restano. Al primo lancio e poi ogni quarto lanci
-- il PALAMITO: dietro al nemico si piantano due boe e fra loro si tende una lenza lunga con cinque ami che
-- penzolano e dondolano (la striscia a terra = avviso). "TIRA!": la lenza scatta verso di te come uno
-- strascico, chi c'e' resta agganciato ("ABBOCCATO!"), rallentato e trascinato verso di te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local RED = Color3.fromRGB(230, 50, 50)
	local WHITE = Color3.fromRGB(250, 250, 250)

	local function longline(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SILVER)
		local e = S.enemy(u, 45)
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 24)
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.5 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local HALF = 7
		local off = 3 -- la lenza parte 3 passi dietro al nemico
		local buoys, hooks = {}, {}
		for i = 1, 2 do
			buoys[i] = {
				S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = RED, life = 2.4 }),
				S.part({ shape = "Cylinder", size = Vector3.new(1.6, 0.3, 0.3), color = WHITE, life = 2.4, transp = 1 }),
			}
		end
		local line = S.part({ size = Vector3.new(0.12, 0.12, HALF * 2), color = c, neon = true, life = 2.4, transp = 1 })
		for i = 1, 5 do
			hooks[i] = S.part({ shape = "Wedge", size = Vector3.new(0.25, 0.9, 0.5), color = SILVER, mat = "Metal", life = 2.4, transp = 1 })
		end
		local function put(o, t)
			local mid = P + d * o + UP * 3
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local bp = mid + side * HALF * s
				buoys[i][1].CFrame = CFrame.new(bp)
				buoys[i][2].CFrame = CFrame.new(bp + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2)
			end
			line.CFrame = CFrame.lookAt(mid, mid + side)
			for i = 1, 5 do
				local hp = mid + side * (i - 3) * 2.6 - UP * 1
				hooks[i].CFrame = CFrame.new(hp) * CFrame.Angles(math.sin(t * 5 + i) * 0.5, 0, 0)
			end
		end
		-- le boe volano al loro posto
		local from = G.pos(u) + UP * 2
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			S.fly(buoys[i][1], from, P + d * off + side * HALF * s + UP * 3, 0.4, 4)
		end
		S.say(u.model, "PALAMITO!", c, 0.7)
		local state = { o = off, go = false }
		S.loop(function(dt, t)
			if not (line.Parent and u.alive) then
				return false
			end
			if t > 0.42 then
				line.Transparency = 0
				buoys[1][2].Transparency = 0
				buoys[2][2].Transparency = 0
				for i = 1, 5 do
					hooks[i].Transparency = 0
				end
				put(state.o, t)
			end
			return t < 2.2
		end, 2.3)
		G.after(0.45, function()
			if not u.alive then
				return
			end
			local len = off + 6
			S.part({ size = Vector3.new(HALF * 2, 0.08, len), color = c, transp = 0.6, life = 1.1,
				cf = S.face(P + d * (off - len / 2) + UP * 0.06, d) })
			S.warn(P, 3, 1, c)
		end, "amo avviso")
		-- TIRA: la lenza scatta verso di te
		G.after(1.4, function()
			if not (u.alive and line.Parent) then
				return
			end
			S.show("label", P + UP * 6, { tx = "TIRA!", c = c, size = 1.2 })
			local seen = {}
			S.anim(0.4, function(a)
				state.o = off - 9 * S.ease.inOut(a)
				local mid = P + d * state.o + UP * 2
				local got = S.sweep(u, mid - side * HALF, mid + side * HALF, 1.6, 7 * k, { knock = 0, slow = 2, fx = item.fx, bag = w }, seen)
				for i = 1, #got do
					local t = got[i]
					S.show("label", G.pos(t) + UP * 4, { tx = "ABBOCCATO!", c = RED, size = 0.9 })
					G.knock(t, G.flatDir(G.pos(t), G.pos(u)) * 40 + UP * 15)
				end
			end, function()
				for i = 1, 2 do
					S.fade(buoys[i][1], 0.4)
					S.fade(buoys[i][2], 0.4)
				end
				S.fade(line, 0.4)
				for i = 1, 5 do
					S.fade(hooks[i], 0.4)
				end
			end)
		end, "amo tira")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.amoBusy or 0) then
				return
			end
			w.amoBusy = G.now() + 2.4
			longline(ps, item, w)
		end,
	}
end
