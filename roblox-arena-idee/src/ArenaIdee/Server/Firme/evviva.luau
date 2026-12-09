-- EVVIVA (stella T, buff): che gioia! saltelli altissimo e corri piu' veloce, come sempre. In piu' fai il
-- coro da stadio e le LETTERE ti rispondono: "DAMMI UNA E!", e una E gialla salta fuori da terra proprio
-- sotto i piedi del nemico come un pupazzo a molla (il cerchio e' l'avviso), "BOING!", poi corre a mettersi
-- in fila dietro di lui. "DAMMI UNA V!"... e cosi' via, lettera dopo lettera, finche' la fila e' completa.
-- "CHE COSA ESCE?" ... "EVVIVA!": tutte le lettere fanno insieme il saltone di gioia, la terra trema e
-- lui vola via tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YELLOW = Color3.fromRGB(255, 215, 50)
	local ORANGE = Color3.fromRGB(255, 140, 40)

	-- barrette di ogni lettera: { x, y, largo, alto, rotazione }
	local E = { { -0.8, 0, 0.5, 2.6, 0 }, { 0, 1.05, 2, 0.5, 0 }, { -0.1, 0, 1.6, 0.5, 0 }, { 0, -1.05, 2, 0.5, 0 } }
	local V = { { -0.5, 0, 0.5, 2.8, 0.35 }, { 0.5, 0, 0.5, 2.8, -0.35 } }
	local I = { { 0, 0, 0.6, 2.6, 0 } }
	local A = { { -0.5, 0, 0.5, 2.8, -0.35 }, { 0.5, 0, 0.5, 2.8, 0.35 }, { 0, -0.3, 1.2, 0.45, 0 } }
	local WORD = { { "E", E }, { "V", V }, { "V", V }, { "I", I }, { "V", V }, { "A", A } }

	local function go(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YELLOW
		local cO = item.colors[2] or ORANGE
		local c = G.fxColor(item.fx, cO)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 4
		local letters = {}
		for i = 1, #WORD do
			local bars = {}
			for j, b in ipairs(WORD[i][2]) do
				bars[j] = {
					p = S.part({ size = Vector3.new(b[3], b[4], 0.5), color = (i % 2 == 1) and cY or cO, life = L }),
					off = CFrame.new(b[1], b[2], 0) * CFrame.Angles(0, 0, b[5]),
				}
			end
			-- pos: centro della lettera (nil = ancora sottoterra)
			letters[i] = { bars = bars, pos = nil, slot = P + d * 4.5 + sd * ((i - 3.5) * 2.6) + UP * 1.6 }
		end
		local st = { jump = 0 }
		S.loop(function(dt, t)
			if not letters[1].bars[1].p.Parent then
				return false
			end
			for i = 1, #letters do
				local l = letters[i]
				local pos = l.pos or (P - UP * 6)
				local wig = l.pos and math.sin(t * 8 + i) * 0.12 or 0
				-- guardano nella tua stessa direzione, cosi' le leggi dritte
				local F = CFrame.lookAt(pos, pos + d) * CFrame.new(0, st.jump, 0) * CFrame.Angles(0, 0, wig)
				for j = 1, #l.bars do
					l.bars[j].p.CFrame = F * l.bars[j].off
				end
			end
			return u.alive
		end, L)
		S.warn(P, 3, 2.35, c)
		for i = 1, #letters do
			local t0 = (i - 1) * 0.36
			S.seq({
				{ t0, function()
					S.say(u.model, "DAMMI UNA " .. WORD[i][1] .. "!", cY, 0.4)
				end },
				{ t0 + 0.6, function()
					if not u.alive then
						return
					end
					local l = letters[i]
					S.anim(0.12, function(a)
						l.pos = P + UP * (-2 + 6 * a)
					end, function()
						S.anim(0.3, function(a)
							l.pos = (P + UP * 4):Lerp(l.slot, a) + UP * (2.5 * 4 * a * (1 - a))
						end)
					end)
					S.show("label", P + UP * 6.5, { tx = WORD[i][1] .. "!", c = cO, size = 0.9 })
					S.hit(u, P, 3, 2 * k, { knock = 3, up = 7, fx = item.fx, bag = bag })
				end },
			})
		end
		S.seq({
			{ 2.5, function()
				S.say(u.model, "CHE COSA ESCE?", cY, 0.5)
				S.warn(P, 5, 0.65, c)
			end },
			{ 2.9, function()
				if not u.alive then
					return
				end
				S.anim(0.4, function(a)
					st.jump = 3 * math.sin(a * math.pi)
				end)
				S.show("label", P + d * 4.5 + UP * 7, { tx = "EVVIVA!", c = cY, size = 1.5 })
				S.show("confetti", P + d * 4 + UP * 4, { n = 30 })
				S.shake(P, 0.5)
			end },
			{ 3.15, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = P, r = 5 })
				S.hit(u, P - d * 1.5, 5.5, 6 * k, { knock = 22, up = 16, fx = item.fx, bag = bag })
			end },
			{ 3.5, function()
				for i = 1, #letters do
					for j = 1, #letters[i].bars do
						S.fade(letters[i].bars[j].p, 0.3)
					end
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
			G.after(0.15, function()
				go(ps, item)
			end, "evviva")
		end,
	}
end
