-- ROSMARINO (stella S, buff): il rametto che ti da' forza resta. In piu' il rametto vola davanti al nemico
-- e si pianta per terra: "PIANTATO!". In un attimo diventa un CESPUGLIO di rosmarino tondo coi fiorellini
-- lilla, che si pota da solo tra gli aghetti che volano, "FRSSS!", e prende la forma di un MONTONE verde.
-- Il montone di rosmarino apre gli occhi, "BEEE!", raspa con lo zoccolo, prende la rincorsa (il cerchio e'
-- l'avviso) e gli da' una gran testata: "TOC!". Poi torna cespuglio e sparisce sottoterra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(45, 95, 60)
	local LILAC = Color3.fromRGB(190, 150, 230)
	local WOOD = Color3.fromRGB(110, 80, 50)
	local EYE = Color3.fromRGB(30, 25, 20)

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LILAC
		local c = G.fxColor(item.fx, cL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = S.ground(P - d * 5.5)
		local L = 3.4
		local function mk(sz, col, shape, mat)
			return S.part({ shape = shape, size = sz, color = col, mat = mat, life = L, cf = CFrame.new(B - UP * 20) })
		end
		local stem = mk(Vector3.new(0.2, 0.2, 2.4), WOOD, nil, "Wood")
		local body = mk(Vector3.new(3.4, 2.6, 4), cG, "Ball", "Grass")
		local head = mk(Vector3.new(1.7, 1.6, 1.9), cG, "Ball", "Grass")
		local horns = { mk(Vector3.new(1, 1, 1), WOOD, "Ball", "Wood"), mk(Vector3.new(1, 1, 1), WOOD, "Ball", "Wood") }
		local eyes = { mk(Vector3.new(0.3, 0.3, 0.3), EYE, "Ball"), mk(Vector3.new(0.3, 0.3, 0.3), EYE, "Ball") }
		local legs = {}
		for i = 1, 4 do
			legs[i] = mk(Vector3.new(0.45, 1.3, 0.45), WOOD, nil, "Wood")
		end
		local flowers = {}
		for i = 1, 3 do
			flowers[i] = mk(Vector3.new(0.45, 0.45, 0.45), cL, "Ball")
		end
		-- form: 0 = cespuglio tondo, 1 = montone; size = crescita; pos/face = dove sta e dove guarda
		local st = { size = 0, form = 0, pos = B, face = d, paw = 0, nod = 0, sprig = 1, hand = 0 }
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			-- il rametto: prima vola dalla tua mano, poi diventa la codina del montone
			local hp = G.pos(u) + d * 2 + UP * 3
			local s = math.max(0.05, st.size)
			local f = st.form
			local base = CFrame.lookAt(st.pos, st.pos + st.face)
			local core = base * CFrame.new(0, (1.3 + 0.4 * f) * s, 0)
			if st.sprig > 0 then
				local sp = hp:Lerp(st.pos + UP * 1.2, st.hand)
				stem.CFrame = CFrame.lookAt(sp, sp + st.face) * CFrame.Angles(-1.2 * st.hand, 0, 0)
			else
				stem.CFrame = core * CFrame.new(0, 0.4 * s, 2 * s) * CFrame.Angles(0.8, 0, 0)
			end
			body.Size = Vector3.new(3.4 - 0.2 * f, 2.6 + 0.4 * (1 - f), 4 - 1 * (1 - f)) * s
			body.CFrame = core
			local hcf = core * CFrame.new(0, 1 * s, -2.1 * s * f) * CFrame.Angles(-st.nod, 0, 0)
			head.Size = Vector3.new(1.7, 1.6, 1.9) * s * f + Vector3.new(0.05, 0.05, 0.05)
			head.CFrame = hcf
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				horns[i].Size = Vector3.new(1, 1, 1) * s * f + Vector3.new(0.05, 0.05, 0.05)
				horns[i].CFrame = hcf * CFrame.new(0.85 * sg * s, 0.35 * s, 0.1 * s)
				eyes[i].CFrame = hcf * CFrame.new(0.4 * sg * s, 0.25 * s, -0.85 * s)
				eyes[i].Transparency = (f > 0.9) and 0 or 1
			end
			for i = 1, 4 do
				local fx = (i <= 2) and 1 or -1
				local sx = (i % 2 == 0) and 1 or -1
				local swing = math.sin(st.paw + i * 1.6) * 0.5 * f
				legs[i].Size = Vector3.new(0.45, 1.3 * f + 0.05, 0.45) * s
				legs[i].CFrame = base * CFrame.new(0.9 * sx * s, 0.65 * s * f, -1.1 * fx * s) * CFrame.Angles(swing, 0, 0)
			end
			for i = 1, 3 do
				local a = i * 2.1 + t * 0.6
				flowers[i].CFrame = core * CFrame.new(math.cos(a) * 1.5 * s, (1.2 - 0.3 * f) * s, math.sin(a) * 1.6 * s)
			end
			return u.alive
		end, L)
		S.say(G.pos(u) + d * 2 + UP * 5, "PIANTATO!", cG, 0.5)
		local back = B
		S.seq({
			{ 0, function()
				S.anim(0.35, function(a)
					st.hand = a
				end)
			end },
			{ 0.35, function()
				S.fx("uproot", { pos = B, r = 1.5 })
				S.anim(0.4, function(a)
					st.size = S.ease.back(a)
				end)
			end },
			{ 0.85, function()
				-- si pota da solo: aghetti che volano, ed ecco il montone
				st.sprig = 0
				S.show("label", B + UP * 5, { tx = "FRSSS!", c = cG, size = 1 })
				S.show("props", B + UP * 2, { c = cG, c2 = cL, n = 12, mode = "ball", size = 0.3 })
				S.anim(0.35, function(a)
					st.form = S.ease.out(a)
				end)
			end },
			{ 1.25, function()
				if not u.alive then
					return
				end
				local e2 = S.enemy(u, 45)
				local Q = S.ground(e2 and G.pos(e2) or P)
				if (Q - B).Magnitude > 16 then
					Q = P
				end
				local fd = G.flatDir(B, Q)
				if fd.Magnitude > 0.1 then
					st.face = fd
				end
				S.say(head, "BEEE!", cL, 0.6)
				S.warn(Q, 3.6, 0.75, c)
				-- raspa e indietreggia per la rincorsa
				back = B - st.face * 1.6
				S.anim(0.5, function(a)
					st.paw = a * 18
					st.pos = B:Lerp(back, S.ease.out(a))
					st.nod = 0.4 * a
				end)
				G.after(0.55, function()
					if not (u.alive and body.Parent) then
						return
					end
					local to = Q - st.face * 2.2
					S.anim(0.22, function(a)
						st.paw = 18 + a * 12
						st.pos = back:Lerp(to, a * a)
						st.nod = 0.4 + 0.3 * a
					end, function()
						if not (u.alive and body.Parent) then
							return
						end
						S.show("label", Q + UP * 6, { tx = "TOC!", c = cL, size = 1.4 })
						S.show("glyphs", Q + UP * 3, { tx = "*", c = cL, n = 5, mode = "orbit", dur = 1 })
						S.shake(Q, 0.5)
						S.hit(u, Q, 3.6, 12 * k, { knock = 28, up = 9, stun = 0.6, fx = item.fx, bag = bag })
						S.anim(0.3, function(a)
							st.pos = to:Lerp(to - st.face * 1.5, S.ease.out(a))
							st.nod = 0.7 * (1 - a)
						end)
					end)
				end, "rosmarino carica")
			end },
			{ 2.6, function()
				S.anim(0.4, function(a)
					st.form = 1 - a
					st.size = 1 - a
				end)
			end },
			{ 3.05, function()
				for _, p in ipairs({ stem, body, head, horns[1], horns[2], eyes[1], eyes[2], legs[1], legs[2], legs[3], legs[4], flowers[1], flowers[2], flowers[3] }) do
					S.fade(p, 0.25)
				end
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
			end, "rosmarino")
		end,
	}
end
