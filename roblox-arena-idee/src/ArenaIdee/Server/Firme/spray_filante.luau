-- SPRAY FILANTE (stella R, shoot): il getto di fili colorati che appiccica resta. Ogni tanto la bomboletta
-- fa "FIUUUH!" e il filo spruzzato prende vita: e' una SERPENTINA vera, un serpentello di stelle filanti con
-- due pompon per occhi! Striscia a esse fino al nemico, poi si alza davanti a lui e ondeggia, "SSSERPENTINA!"
-- (il cerchio avvisa), e di colpo scatta in avanti: "ZAC!". Gli scoppia addosso in una pioggia di fili
-- colorati che lo lasciano appiccicato e confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local COLS = { Color3.fromRGB(240, 60, 170), Color3.fromRGB(160, 230, 60), Color3.fromRGB(70, 190, 245) }
	local NS = 10

	local function snake(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cols = { item.colors[1] or COLS[1], item.colors[2] or COLS[2], item.colors[3] or COLS[3] }
		local c = G.fxColor(item.fx, cols[1])
		local A = S.ground(G.pos(u))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local dist = math.max(4, (P - A).Magnitude - 3)
		local L = 2.8
		local segs = {}
		for i = 1, NS do
			segs[i] = S.part({ size = Vector3.new(0.45, 0.45, 1.3), color = cols[(i % 3) + 1], neon = true, life = L, cf = CFrame.new(A + UP * 0.5) })
		end
		local eyes = {}
		for i = 1, 2 do
			eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.new(1, 1, 1), mat = "Fabric", life = L })
		end
		local st = { s = 0, rise = 0, sway = 0, lunge = 0, on = true }
		local function path(s)
			return A + d * (s * dist) + side * (math.sin(s * math.pi * 3) * 1.6) + UP * 0.5
		end
		S.loop(function(dt, t)
			if not (st.on and segs[1].Parent) then
				return false
			end
			local pts = {}
			for i = 0, NS do
				local f = math.max(0, 1 - i / 4)
				local p = path(math.max(0, st.s - i * 0.07))
				p = p + UP * (st.rise * 3.5 * f) + side * (math.sin(t * 7) * st.sway * f)
				p = p:Lerp(P + UP * 2.5, st.lunge * f)
				pts[i] = p
			end
			for i = 1, NS do
				local a, b = pts[i - 1], pts[i]
				if (a - b).Magnitude > 0.05 then
					segs[i].CFrame = CFrame.lookAt((a + b) / 2, a)
				end
			end
			local head = CFrame.lookAt(pts[0], pts[0] + (pts[0] - pts[1]))
			eyes[1].CFrame = head * CFrame.new(-0.3, 0.35, 0)
			eyes[2].CFrame = head * CFrame.new(0.3, 0.35, 0)
			return true
		end, L)
		S.say(G.pos(u) + UP * 6, "FIUUUH!", cols[2], 0.6)
		S.anim(0.8, function(a)
			st.s = a
		end)
		S.seq({
			{ 0.8, function()
				S.anim(0.3, function(a)
					st.rise = S.ease.out(a)
					st.sway = 0.8 * a
				end)
				S.say(P + UP * 7, "SSSERPENTINA!", cols[3], 0.8)
				S.warn(P, 3, 0.75, c)
			end },
			{ 1.55, function()
				st.sway = 0
				S.anim(0.12, function(a)
					st.lunge = a
				end)
			end },
			{ 1.67, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "ZAC!", c = cols[1], size = 1.3 })
				S.show("confetti", P + UP * 3, { c = cols[1], c2 = cols[3], n = 14 })
				local _, list = S.hit(u, P, 3, 8 * k, { knock = 10, stun = 0.3, fx = item.fx, bag = bag })
				for i = 1, #(list or {}) do
					S.status(list[i].u, "glue", 1.2)
					S.status(list[i].u, "confuse", 1.4)
				end
				st.on = false
				for i = 1, NS do
					local s = segs[i]
					local to = s.Position + Vector3.new(math.random() * 8 - 4, 3 + math.random() * 3, math.random() * 8 - 4)
					S.fly(s, s.Position, to, 0.5, 2, function()
						S.fade(s, 0.3)
					end, 2)
				end
				for i = 1, 2 do
					S.fade(eyes[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or G.now() < (w.filT or 0) then
				return
			end
			w.filT = G.now() + 5
			G.after(0.1, function()
				snake(ps, item, w)
			end, "spray_filante")
		end,
	}
end
