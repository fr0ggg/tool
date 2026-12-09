-- BANCALE (stella T, build): la rampa al volo per saltare sopra a tutti resta. In piu' sotto il nemico
-- cade un BANCALE gigante di legno chiaro: "CONSEGNA!". Le assi saltano su una dopo l'altra come i tasti
-- di un pianoforte, "TIC TAC TOC...", un'onda che corre verso di lui e lo fa sobbalzare (il cerchio e'
-- l'avviso). Poi il bancale scricchiola, si carica... e si impenna di colpo come un trampolino:
-- "TRAMPOLINO!", e lo spara in alto in una nuvola di trucioli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(225, 190, 135)
	local DARKW = Color3.fromRGB(160, 115, 70)
	local NS = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cD = item.colors[2] or DARKW
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 170, 60))
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir or Vector3.new(0, 0, -1)
				end
				-- cardine a terra: il nemico sta a 9 studs dal cardine, sulla sesta asse
				local H = P - d * 9
				local L = 3.9
				local beams, slats = {}, {}
				for i = 1, 3 do
					beams[i] = S.part({ size = Vector3.new(0.8, 0.8, 12), color = cD, mat = "Wood", life = L })
				end
				for i = 1, NS do
					slats[i] = S.part({ size = Vector3.new(6, 0.35, 1.1), color = cW, mat = "WoodPlanks", life = L })
				end
				local st = { drop = 7, tilt = 0, front = -2 }
				S.loop(function()
					if not slats[1].Parent then
						return false
					end
					local F = CFrame.lookAt(H, H + d) * CFrame.Angles(st.tilt, 0, 0)
					for i = 1, 3 do
						beams[i].CFrame = F * CFrame.new((i - 2) * 2.4, 0.4 + st.drop, -6)
					end
					for i = 1, NS do
						local h = math.max(0, 1 - math.abs(st.front - i)) * 1.4
						slats[i].CFrame = F * CFrame.new(0, 0.98 + h + st.drop, -(0.85 + (i - 1) * 1.72)) * CFrame.Angles(h * 0.25, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.drop = 7 * (1 - S.ease.bounce(a))
				end, function()
					S.fx("thud", { pos = P, r = 4 })
				end)
				S.say(P + UP * 7, "CONSEGNA!", cW, 0.7)
				S.seq({
					{ 0.25, function()
						S.warn(P, 3.5, 0.9, c)
					end },
					{ 0.45, function()
						S.show("label", H + d * 3 + UP * 4, { tx = "TIC TAC TOC...", c = cW, size = 0.9 })
						S.anim(0.95, function(a)
							st.front = a * (NS + 1.5)
						end)
					end },
					{ 1.15, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "TOC!", c = cD, size = 1 })
						S.hit(u, P, 3.5, 4 * k, { knock = 4, up = 14, bag = rec })
					end },
					{ 1.5, function()
						S.say(P + d * 3 + UP * 3, "CRIIIK...", cD, 0.6)
						S.warn(P, 4, 0.75, c)
						S.anim(0.6, function(a)
							st.tilt = -0.07 * a
						end)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.16, function(a)
							st.tilt = -0.07 + 0.62 * S.ease.out(a)
						end)
						S.show("label", P + UP * 7, { tx = "TRAMPOLINO!", c = cW, size = 1.3 })
						S.show("smoke", P + UP, { c = cW, c2 = cD, n = 10, r = 4 })
						S.hit(u, P, 4, 9 * k, { knock = 14, up = 38, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						local t0 = st.tilt
						S.anim(0.45, function(a)
							st.tilt = t0 * (1 - S.ease.bounce(a))
						end)
					end },
					{ 3.5, function()
						for i = 1, 3 do
							S.fade(beams[i], 0.3)
						end
						for i = 1, NS do
							S.fade(slats[i], 0.3)
						end
					end },
				})
			end, "bancale")
		end,
	}
end
