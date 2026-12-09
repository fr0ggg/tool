-- CERCATUBI (stella N, strike): bip bip, i fulmini che trovano i nemici partono come sempre. In piu' il
-- cercatubi gigante scivola per terra giocando ad acqua e fuoco: "FREDDO...", "TIEPIDO...", "BOLLENTE!",
-- con i bip sempre piu' fitti. Sotto il nemico trova una TRAVE del pavimento (l'asse si illumina, cerchio
-- d'avviso): "TROVATA!". Un martellone cala sull'altra punta dell'asse, "TOC!", e l'asse fa da altalena:
-- il nemico parte per aria, "CATAPULTA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 200, 40)
	local GREEN = Color3.fromRGB(90, 255, 120)
	local WOOD = Color3.fromRGB(160, 110, 65)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cY = item.colors[1] or YEL
			local cB = item.colors[2] or Color3.fromRGB(30, 30, 35)
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			local L = 4
			local start = S.ground(G.pos(u) + dir * 3)
			local scan = S.part({ size = Vector3.new(1.8, 0.7, 2.8), color = cY, life = L })
			local screen = S.part({ size = Vector3.new(1.2, 0.1, 1), color = GREEN, neon = true, life = L })
			local st = { pos = start, d = dir }
			S.loop(function(dt, t)
				if not scan.Parent then
					return false
				end
				local cf = S.face(st.pos + UP * 0.5, st.d)
				scan.CFrame = cf
				screen.CFrame = cf * CFrame.new(0, 0.38, -0.3)
				return S.alive(rec)
			end, L)
			S.say(scan, "BIP?", cY, 0.5)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(start, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local mid = start:Lerp(P, 0.5)
				local pts = { start, mid + side * 4, P - side * 3 - d * 1.5, P }
				local words = { { "FREDDO...", Color3.fromRGB(120, 170, 255) }, { "TIEPIDO...", Color3.fromRGB(255, 200, 90) }, { "BOLLENTE!", Color3.fromRGB(255, 70, 40) } }
				-- tre tratti a zig-zag, a ogni tappa un bip e una parola
				for i = 1, 3 do
					G.after((i - 1) * 0.33, function()
						if not scan.Parent then
							return
						end
						local a0, a1 = pts[i], pts[i + 1]
						local dd = G.flatDir(a0, a1)
						if dd.Magnitude > 0.1 then
							st.d = dd
						end
						S.anim(0.3, function(a)
							st.pos = a0:Lerp(a1, a)
						end, function()
							S.show("label", a1 + UP * 4, { tx = words[i][1], c = words[i][2], size = 0.6 + i * 0.15 })
							screen.Color = words[i][2]
						end)
					end, "cercatubi passo")
				end
				-- l'asse del pavimento: pivot al centro, il nemico su una punta, il martello sull'altra
				local C = P + d * 3.5 + UP * 0.25
				local E = P + d * 8
				local board = S.part({ size = Vector3.new(2, 0.35, 10), color = WOOD, mat = "Wood", life = L - 0.3, transp = 1 })
				local pivot = S.part({ size = Vector3.new(2.2, 0.5, 0.6), color = cB, life = L - 0.3, transp = 1, cf = CFrame.new(C) })
				local head = S.part({ size = Vector3.new(2, 2, 3.4), color = Color3.fromRGB(110, 110, 120), mat = "Metal", life = L - 0.3, transp = 1 })
				local stick = S.part({ size = Vector3.new(0.5, 5, 0.5), color = WOOD, mat = "Wood", life = L - 0.3, transp = 1 })
				local hb = { y = 9, tilt = 0 }
				S.loop(function()
					if not board.Parent then
						return false
					end
					board.CFrame = CFrame.lookAt(C, C + d) * CFrame.Angles(hb.tilt, 0, 0)
					local hc = CFrame.lookAt(E + UP * hb.y, E + UP * hb.y + side)
					head.CFrame = hc
					stick.CFrame = hc * CFrame.new(0, 3.4, 0)
					return S.alive(rec)
				end, L)
				S.seq({
					{ 1.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						board.Transparency = 0
						pivot.Transparency = 0
						S.say(scan, "TROVATA LA TRAVE!", cY, 0.8)
						S.warn(P, 3, 0.85, c)
						S.show("sparkle", C + UP, { c = GREEN, n = 8 })
					end },
					{ 1.3, function()
						head.Transparency = 0
						stick.Transparency = 0
						S.say(E + UP * 12, "ORA LA FISSO!", cY, 0.6)
					end },
					{ 1.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.1, function(a)
							hb.y = 9 - 7.6 * a
						end)
						S.anim(0.12, function(a)
							hb.tilt = -0.42 * S.ease.out(a)
						end)
						S.show("label", E + UP * 5, { tx = "TOC!", c = cY, size = 1 })
						S.show("label", P + UP * 8, { tx = "CATAPULTA!", c = WOOD, size = 1.2 })
						S.hit(u, P, 3, 10 * k, { knock = 6, up = 26, stun = 0.5, fx = item.fx, bag = rec })
						S.fx("thud", { pos = E, r = 2.5 })
					end },
					{ 2.4, function()
						S.anim(0.4, function(a)
							hb.tilt = -0.42 * (1 - S.ease.bounce(a))
							hb.y = 1.4 + 6 * a
						end)
						S.say(scan, "BIP BIP... TUTTO A POSTO!", GREEN, 0.7)
					end },
					{ 3.1, function()
						S.fade(board, 0.3)
						S.fade(pivot, 0.3)
						S.fade(head, 0.3)
						S.fade(stick, 0.3)
						S.fade(scan, 0.3)
						S.fade(screen, 0.3)
					end },
				})
			end, "cercatubi")
		end,
	}
end
