-- TEGOLA (stella I, lancio): sopra il nemico compare una falda di tetto inclinata, "TETTO NUOVO!". Le
-- tegole scivolano giu' una dopo l'altra e saltano giu' dal bordo girando: ognuna ha il suo cerchietto
-- dove cadra' ("TIC! TAC! TIC! TAC!"). Poi il tetto intero scricchiola, "ATTENTO ALLA TESTA!", scivola via
-- e si schianta di piatto sul nemico: "CRASH!", e si rompe in cocci che schizzano tutt'intorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BEAM = Color3.fromRGB(120, 80, 45)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local red = item.colors[1] or Color3.fromRGB(185, 80, 50)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(130, 45, 30))
			local W = 8
			local P, d, side, ridge, edge, roof
			local function ok()
				return S.alive(rec) and u.alive and P ~= nil
			end
			local function putRoof(off)
				if roof and roof.Parent then
					local a, b = ridge + off, edge + off
					roof.CFrame = CFrame.lookAt((a + b) / 2, b)
				end
			end
			S.seq({
				{ 0.2, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 50)
					P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 16))
					d = G.flatDir(G.pos(u), P)
					if d.Magnitude < 0.5 then
						d = dir
					end
					side = Vector3.new(-d.Z, 0, d.X)
					ridge = P + d * 8 + UP * 12
					edge = P + d * 2 + UP * 8
					roof = S.part({ size = Vector3.new(W, 0.5, (ridge - edge).Magnitude), color = BEAM, mat = "Wood", life = 3.4 })
					S.anim(0.35, function(a)
						putRoof(UP * (12 * (1 - S.ease.out(a))))
					end)
					S.say(ridge + UP * 2, "TETTO NUOVO!", red, 0.8)
				end },
			})
			-- quattro tegole che scivolano e saltano giu' dal bordo
			local TX = { "TIC!", "TAC!", "TIC!", "TAC!" }
			for i = 1, 4 do
				G.after(0.6 + (i - 1) * 0.25, function()
					if not ok() then
						return
					end
					local x = (i - 2.5) * 1.8
					local e = S.enemy(u, 50)
					local T = S.ground(e and G.pos(e) or P) + side * (x * 1.2)
					local a, b = ridge + side * x + UP * 0.4, edge + side * x + UP * 0.4
					local tile = S.part({ size = Vector3.new(1.6, 0.3, 1.3), color = red, mat = "Brick", life = 1.3 })
					S.warn(T, 2.5, 0.7, c)
					S.anim(0.3, function(t)
						if tile.Parent then
							tile.CFrame = CFrame.lookAt(a:Lerp(b, t * t), b)
						end
					end, function()
						S.fly(tile, b, T + UP * 0.4, 0.4, 2, function()
							S.remove(tile)
							if not ok() then
								return
							end
							S.show("label", T + UP * 3.5, { tx = TX[i], c = red, size = 0.7 })
							S.fx("poof", { c = red, pos = T, r = 2 })
							S.hit(u, T, 2.5, 3 * k, { knock = 8, stun = 0.25, fx = item.fx, bag = rec })
						end, 1.5)
					end)
				end, "tegola")
			end
			-- finale: il tetto intero scivola giu' e si schianta
			S.seq({
				{ 1.9, function()
					if not ok() then
						return
					end
					S.say(edge + UP * 2, "ATTENTO ALLA TESTA!", c, 0.7)
					S.show("shake", edge, { n = 3 })
					S.warn(P + d * 2, 5, 0.75, c)
				end },
				{ 2.35, function()
					if not (ok() and roof.Parent) then
						return
					end
					local from = roof.CFrame
					local to = S.face(P + d * 2 + UP * 0.4, d)
					S.anim(0.3, function(a)
						if roof.Parent then
							roof.CFrame = from:Lerp(to, a * a)
						end
					end)
				end },
				{ 2.65, function()
					if not ok() then
						return
					end
					S.show("label", P + UP * 6, { tx = "CRASH!", c = red, size = 1.3 })
					S.fx("quake", { pos = P, r = 6 })
					S.hit(u, P + d * 2, 5, 7 * k, { knock = 30, up = 10, stun = 0.4, fx = item.fx, bag = rec })
					S.remove(roof)
					for i = 1, 5 do
						local ang = i * math.pi * 2 / 5
						local dd = Vector3.new(math.cos(ang), 0, math.sin(ang))
						local bit = S.part({ size = Vector3.new(1.4, 0.3, 1.1), color = red, mat = "Brick", life = 1.2 })
						S.fly(bit, P + d * 2 + UP, S.ground(P + d * 2 + dd * 8) + UP * 0.2, 0.6, 4, nil, 2)
					end
				end },
			})
		end,
	}
end
