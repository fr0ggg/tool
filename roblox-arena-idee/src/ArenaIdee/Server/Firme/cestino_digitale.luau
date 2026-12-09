-- CESTINO DEL COMPUTER (stella O, force): il risucchio che porta via i nemici come file inutili resta. Al
-- primo uso e poi ogni tre, accanto al nemico piomba un cestino a righe pieno zeppo di file buttati (palle
-- di carta che spuntano dal bordo). Il cestino trema e borbotta: "RIPRISTINO 3 ELEMENTI...". E i file
-- tornano indietro! Due palle di carta saltano fuori ad arco e gli piombano in testa (il cerchio e'
-- l'avviso), "TOC! TOC!", e la terza e' un pallone di carta enorme: "RIPRISTINATO!". Poi il cestino,
-- finalmente vuoto e leggero, fa un saltello contento e sparisce: "VUOTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(190, 195, 205)
	local SKY = Color3.fromRGB(100, 190, 255)
	local PAPER = Color3.fromRGB(248, 246, 238)

	local function restore(ps, item)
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
		local cB = item.colors[1] or GREY
		local c = G.fxColor(item.fx, item.colors[2] or SKY)
		local L = 3.4
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local B = P + d:Cross(UP) * 5.5
		local st = { y = 18, wob = 0, s = 1 }
		local body = S.part({ shape = "Cylinder", size = Vector3.new(4.4, 3.6, 3.6), color = cB, mat = "Metal", life = L })
		local ribs = {}
		for i = 1, 6 do
			ribs[i] = S.part({ size = Vector3.new(0.25, 4, 0.25), color = c, neon = true, life = L })
		end
		local balls = {}
		for i = 1, 4 do
			balls[i] = S.part({ shape = "Ball", size = Vector3.new(1.4, 1.4, 1.4), color = PAPER, mat = "Fabric", life = L })
		end
		local hidden = {}
		S.loop(function(dt, t)
			if not body.Parent then
				return false
			end
			local top = CFrame.new(B + UP * (st.y + 2.2 * st.s)) * CFrame.Angles(st.wob * math.sin(t * 30), 0, st.wob * math.cos(t * 27))
			body.Size = Vector3.new(4.4 * st.s, 3.6 * st.s, 3.6 * st.s)
			body.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 6 do
				local a = i * math.pi / 3
				ribs[i].Size = Vector3.new(0.25, 4 * st.s, 0.25)
				ribs[i].CFrame = top * CFrame.new(math.cos(a) * 1.85 * st.s, 0, math.sin(a) * 1.85 * st.s)
			end
			for i = 1, 4 do
				if not hidden[i] then
					local a = i * 1.7
					balls[i].CFrame = top * CFrame.new(math.cos(a) * 0.9 * st.s, 2.1 * st.s, math.sin(a) * 0.9 * st.s)
				end
			end
			return true
		end, L)
		-- arriva dal cielo
		S.anim(0.3, function(a)
			st.y = 18 * (1 - a * a)
		end, function()
			S.fx("thud", { pos = B, r = 2.5 })
			st.wob = 0.06
			S.say(B + UP * 7, "RIPRISTINO 3 ELEMENTI...", c, 0.9)
		end)
		S.warn(P, 3.5, 1.0, c)
		-- un file torna indietro: vola ad arco dal bordo del cestino alla testa del nemico
		local function throw(i, big)
			if not (u.alive and body.Parent) then
				return
			end
			hidden[i] = true
			local b = balls[i]
			if big then
				b.Size = Vector3.new(3.4, 3.4, 3.4)
			end
			local from = b.Position
			S.anim(0.45, function(a)
				b.CFrame = CFrame.new(from:Lerp(P + UP * 1.5, a) + UP * (9 * a * (1 - a))) * CFrame.Angles(a * 6, a * 4, 0)
			end, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = big and "RIPRISTINATO!" or "TOC!", c = big and c or PAPER, size = big and 1.3 or 0.9 })
				if big then
					S.hit(u, P, 4, 9 * k, { knock = 14, up = 8, stun = 0.8, fx = item.fx, bag = bag })
					S.show("props", P + UP * 2, { c = PAPER, n = 8, mode = "ball" })
					S.shake(P, 0.5)
				else
					S.hit(u, P, 3.5, 4 * k, { knock = 5, fx = item.fx, bag = bag })
				end
				S.fade(b, 0.3)
			end)
		end
		S.seq({
			{ 0.85, function() throw(1) end },
			{ 1.0, function()
				S.warn(P, 4, 1.1, c)
			end },
			{ 1.2, function() throw(2) end },
			{ 1.65, function()
				st.wob = 0.15
				throw(3, true)
			end },
			{ 1.7, function()
				hidden[4] = true
				S.fade(balls[4], 0.3)
			end },
			{ 2.4, function()
				st.wob = 0
				S.say(B + UP * 7, "VUOTO!", PAPER, 0.6)
				S.anim(0.5, function(a)
					st.y = 2.5 * math.sin(a * math.pi)
					st.s = 1 - 0.9 * a
				end)
			end },
			{ 2.9, function()
				S.fx("poof", { c = cB, pos = B + UP, r = 2 })
				S.fade(body, 0.2)
				for i = 1, 6 do
					S.fade(ribs[i], 0.2)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.binT or 0) then
				return
			end
			w.binT = G.now() + 3.2
			restore(ps, item)
		end,
	}
end
