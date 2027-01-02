-- TIRO ALLA FUNE (stella L, force): il richiamo normale che trascina i nemici resta. Al primo colpo e poi
-- ogni quattro una fune col fazzoletto rosso si aggancia al nemico e tre guantoni bianchi la afferrano dalla
-- tua parte: "OH... ISSA!" e "ISSA!!", due strattoni. Lui punta i piedi e tira indietro... e proprio allora
-- i guantoni MOLLANO tutti insieme: "MOLLATE!", la fune schiocca all'indietro e lui finisce a gambe all'aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HEMP = Color3.fromRGB(200, 170, 110)
	local RED = Color3.fromRGB(230, 40, 40)
	local GLOVE = Color3.fromRGB(250, 250, 245)

	local function seg(p, a, b)
		p.Size = Vector3.new(0.45, 0.45, math.max(0.1, (b - a).Magnitude))
		p.CFrame = CFrame.lookAt((a + b) / 2, b)
	end

	local function rope(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		w.funeBusy = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cR = item.colors[1] or HEMP
		local c = G.fxColor(item.fx, RED)
		local L = 3.1
		local line = S.part({ size = Vector3.new(0.45, 0.45, 1), color = cR, mat = "Fabric", life = L })
		local flag = S.part({ size = Vector3.new(0.9, 1.4, 0.1), color = RED, mat = "Fabric", life = L })
		local mark = S.part({ size = Vector3.new(6, 0.08, 0.5), color = Color3.new(1, 1, 1), life = L })
		local gloves = {}
		for i = 1, 3 do
			gloves[i] = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.1, 1.1), color = GLOVE, life = L })
		end
		local st = { lean = 0, snap = 0, open = 0, mid0 = nil }
		local B = G.pos(e)
		S.loop(function(dt, t)
			if not line.Parent then
				return false
			end
			if e.alive then
				B = G.pos(e)
			end
			local A = G.pos(u) + UP * 1.2
			local d = G.flatDir(A, B)
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			-- la fune: a "MOLLATE!" il capo libero vola verso di lui
			local A2 = A:Lerp(B, st.snap)
			seg(line, A2, B + UP * 0.5)
			local m = A2:Lerp(B, 0.5) + UP * (math.sin(t * 12) * 0.2)
			flag.CFrame = CFrame.lookAt(m - UP * 0.8, m - UP * 0.8 + d) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.3)
			if not st.mid0 then
				st.mid0 = S.ground(m)
			end
			mark.CFrame = S.face(st.mid0 + UP * 0.05, d) * CFrame.Angles(0, math.pi / 2, 0)
			for i = 1, 3 do
				local f = 0.12 + i * 0.09 - st.lean * 0.05
				local gp = A2:Lerp(B, f) + UP * (0.3 + st.open * i * 1.5)
				gloves[i].CFrame = CFrame.new(gp) * CFrame.Angles(0, t * st.open * 8, 0)
			end
			return t < L
		end, L)
		S.warn(S.ground(B), 3.5, 0.75, c)
		S.say(u.model, "TUTTI ALLA FUNE!", cR, 0.7)
		local function tug(word)
			if not (u.alive and e.alive) then
				return
			end
			S.anim(0.25, function(a)
				st.lean = math.sin(a * math.pi)
			end)
			S.show("label", G.pos(e) + UP * 5, { tx = word, c = c, size = 1.1 })
			S.hitOne(u, e, 2 * k, { knock = 0, slow = 0.6, fx = item.fx, bag = bag })
			G.knock(e, G.flatDir(G.pos(e), G.pos(u)) * 22)
		end
		S.seq({
			{ 0.45, function()
				S.say(u.model, "OH...", cR, 0.4)
			end },
			{ 0.8, function()
				tug("ISSA!")
			end },
			{ 1.3, function()
				tug("ISSA!!")
			end },
			{ 1.6, function()
				if not e.alive then
					return
				end
				st.P = S.ground(G.pos(e))
				S.say(G.pos(e) + UP * 4, "NON MI MUOVO!", c, 0.6)
				S.warn(st.P, 4.5, 0.65, c)
			end },
			{ 2.25, function()
				if not u.alive then
					return
				end
				S.show("label", G.pos(u) + UP * 5, { tx = "MOLLATE!", c = GLOVE, size = 1.2 })
				S.anim(0.35, function(a)
					st.open = a
					st.snap = S.ease.out(a)
				end)
				local P = st.P or S.ground(B)
				S.show("ring", P + UP, { c = cR, r = 5, n = 2 })
				S.show("smoke", P, { c = Color3.fromRGB(190, 160, 120), n = 7 })
				local n = S.hit(u, P, 4.5, 9 * k, { knock = 34, up = 16, stun = 0.8, fx = item.fx, bag = bag })
				if n > 0 then
					S.show("label", P + UP * 6, { tx = "PATAPUNFETE!", c = c, size = 1.3 })
				end
			end },
			{ 2.65, function()
				S.fade(line, 0.35)
				S.fade(flag, 0.35)
				S.fade(mark, 0.35)
				for i = 1, 3 do
					S.fade(gloves[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.funeBusy or 0) then
				return
			end
			G.after(0.15, function()
				rope(ps, item, w)
			end, "tiro_fune")
		end,
	}
end
