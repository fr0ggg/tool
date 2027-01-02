-- CODICE QR (stella O, trap): il QR che spedisce lontano chi lo inquadra resta. In piu' sotto il nemico si
-- stende un QR gigante a quadretti bianchi e neri e una riga laser rossa ci passa sopra avanti e indietro:
-- "BIP... LETTURA..." (il quadrato e' l'avviso). "LINK APERTO!": i quadretti neri saltano su come tasti
-- di un pianoforte, fila dopo fila, "TAC-TAC-TAC!", e chi c'e' sopra fa un rimbalzone in aria e atterra
-- tutto confuso. Il QR si richiude in un lampo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(25, 25, 30)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local RED = Color3.fromRGB(255, 40, 40)
	-- 1 = quadretto nero (gli angoli sono neri come nei QR veri)
	local PAT = { 1, 0, 1, 1, 0, 1, 0, 0, 1, 1, 0, 1, 1, 0, 1, 1 }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cK = item.colors[1] or BLACK
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, RED)
			local L = 3.4
			local T = 2.1 * sz
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local base = CFrame.lookAt(P, P + d)
				local tiles = {}
				for i = 1, 16 do
					tiles[i] = S.part({ size = Vector3.new(T - 0.1, 0.2, T - 0.1), color = PAT[i] == 1 and cK or cW, life = L })
				end
				local laser = S.part({ size = Vector3.new(T * 4 + 0.6, 0.3, 0.3), color = RED, neon = true, life = 1.3 })
				-- h[riga]: quanto saltano su i quadretti neri di quella riga; g: quanto e' grande il QR
				local st = { h = { 0, 0, 0, 0 }, g = 0, scan = -1 }
				S.loop(function(dt, t)
					if not tiles[1].Parent then
						return false
					end
					for i = 1, 16 do
						local row = math.floor((i - 1) / 4) + 1
						local col = (i - 1) % 4 + 1
						local h = PAT[i] == 1 and st.h[row] or 0
						tiles[i].Size = Vector3.new((T - 0.1) * st.g + 0.05, 0.2 + h, (T - 0.1) * st.g + 0.05)
						tiles[i].CFrame = base * CFrame.new((col - 2.5) * T * st.g, 0.15 + h / 2, (row - 2.5) * T * st.g)
					end
					if laser.Parent then
						laser.CFrame = base * CFrame.new(0, 0.5, st.scan * T * 2)
					end
					return true
				end, L)
				S.anim(0.3, function(a)
					st.g = S.ease.back(a)
				end)
				S.warn(P, 2.4 * T, 1.15, c)
				S.say(P + UP * 5, "BIP... LETTURA...", RED, 1)
				S.anim(0.9, function(a)
					st.scan = math.cos(a * math.pi * 2 + math.pi)
				end, function()
					S.remove(laser)
				end)
				S.seq({
					{ 1.0, function()
						S.show("label", P + UP * 6, { tx = "LINK APERTO!", c = cK, size = 1.1 })
						for r = 1, 4 do
							G.after((r - 1) * 0.08, function()
								S.anim(0.35, function(a)
									st.h[r] = 3 * math.sin(a * math.pi)
								end)
							end, "qr riga")
						end
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "TAC-TAC-TAC!", c = cW, size = 1 })
						S.show("props", P + UP, { mode = "cube", c = cK, c2 = cW, n = 8 })
						local _, list = S.hit(u, P, 2.4 * T, 9 * k, { knock = 4, up = 40, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "confuse", 1.5)
						end
					end },
					{ 2.2, function()
						S.flash(P + UP, cW, 4)
						S.anim(0.25, function(a)
							st.g = 1 - a
						end)
					end },
				})
			end, "codice qr")
		end,
	}
end
