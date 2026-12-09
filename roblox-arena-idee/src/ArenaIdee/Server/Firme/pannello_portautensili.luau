-- PANNELLO PORTAUTENSILI (stella T, shoot): la raffica di attrezzi appesi che partono insieme resta. Al primo
-- tiro e poi ogni quattro accanto al nemico sale il PANNELLO FORATO, pieno di pioli di legno. I pioli si
-- svegliano e fanno la ola, una colonna dopo l'altra: "TIC TIC TIC!". Poi quelli in mezzo spingono fuori
-- tutti insieme e disegnano un PUGNO DI PIOLI in rilievo, "TOC!" (il cerchio e' l'avviso). Per finire
-- "E ORA... TUTTI!": l'intero pannello spara fuori i pioli come un muro che avanza, "SPINTONE!".
-- I pioli rientrano a onda e il pannello torna giu': "IN ORDINE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(200, 160, 110)
	local FRAME = Color3.fromRGB(200, 50, 45)
	local PEG = Color3.fromRGB(235, 205, 150)
	local NX, NY = 5, 4

	local function go(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 45)
		if not e then
			return
		end
		w.pegT = G.now() + 3.3
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or BOARD
		local cF = item.colors[2] or FRAME
		local c = G.fxColor(item.fx, cF)
		local U = G.pos(u)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(U, P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = S.ground(P + side * 4.6)
		local L = 3.3
		local board = S.part({ size = Vector3.new(0.4, 6.6, 8.4), color = cB, mat = "Cardboard", life = L })
		local frame = S.part({ size = Vector3.new(0.3, 7.2, 9), color = cF, mat = "Wood", life = L })
		local pegs, out = {}, {}
		for i = 1, NX * NY do
			pegs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.9, 0.9), color = PEG, mat = "Wood", life = L })
			out[i] = 0
		end
		local st = { rise = 0 }
		local function idx(ix, iy)
			return (iy - 1) * NX + ix
		end
		S.loop(function()
			if not board.Parent then
				return false
			end
			local Bc = B + UP * (3.8 - 8 * (1 - st.rise))
			board.CFrame = CFrame.lookAt(Bc, Bc + d)
			frame.CFrame = CFrame.lookAt(Bc + side * 0.15, Bc + side * 0.15 + d)
			for ix = 1, NX do
				for iy = 1, NY do
					local i = idx(ix, iy)
					local len = 0.8 + out[i]
					local pp = Bc + d * ((ix - 3) * 1.6) + UP * ((iy - 2.5) * 1.5) - side * (0.2 + len / 2)
					pegs[i].Size = Vector3.new(len, 0.9, 0.9)
					pegs[i].CFrame = CFrame.lookAt(pp, pp + d)
				end
			end
			return u.alive
		end, L)
		local function push(list, amt, t)
			for _, i in ipairs(list) do
				local o0 = out[i]
				S.anim(t, function(a)
					out[i] = o0 + (amt - o0) * S.ease.out(a)
				end)
			end
		end
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(B + UP * 8.5, "PIOLI PRONTI!", cF, 0.6)
		S.warn(P, 3.6, 1.0, c)
		for ix = 1, NX do
			G.after(0.25 + ix * 0.1, function()
				local col = {}
				for iy = 1, NY do
					col[#col + 1] = idx(ix, iy)
				end
				push(col, 1.2, 0.08)
				G.after(0.12, function()
					push(col, 0, 0.08)
				end, "pannello ola giu'")
			end, "pannello ola")
		end
		local fist = {}
		for ix = 2, 4 do
			for iy = 2, 4 do
				fist[#fist + 1] = idx(ix, iy)
			end
		end
		S.seq({
			{ 0.4, function()
				S.show("label", B + UP * 7, { tx = "TIC TIC TIC!", c = PEG, size = 0.8 })
			end },
			{ 0.9, function()
				push(fist, 3.4, 0.1)
			end },
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "TOC!", c = cF, size = 1 })
				S.hit(u, P, 3.6, 4 * k, { knock = 10, stun = 0.5, fx = item.fx, bag = bag })
			end },
			{ 1.25, function()
				push(fist, 0, 0.2)
				S.say(B + UP * 8.5, "E ORA... TUTTI!", cF, 0.6)
				S.warn(P, 4.2, 0.8, c)
			end },
			{ 1.95, function()
				local all = {}
				for i = 1, NX * NY do
					all[i] = i
				end
				push(all, 4.4, 0.12)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SPINTONE!", c = cF, size = 1.3 })
				S.show("props", P + UP * 2, { c = PEG, c2 = cB, mode = "cyl", n = 6, r = 2 })
				S.hit(u, P, 4.2, 7 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for ix = 1, NX do
					G.after(ix * 0.06, function()
						local col = {}
						for iy = 1, NY do
							col[#col + 1] = idx(ix, iy)
						end
						push(col, 0, 0.1)
					end, "pannello rientro")
				end
				S.say(B + UP * 8.5, "IN ORDINE!", cB, 0.5)
			end },
			{ 2.85, function()
				S.fade(board, 0.3)
				S.fade(frame, 0.3)
				for i = 1, NX * NY do
					S.fade(pegs[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.pegT or 0) then
				return
			end
			go(ps, item, w)
		end,
	}
end
