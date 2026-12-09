-- CANOTTIERA (stella Q, buff): braccia libere, colpi piu' forti e passo svelto come sempre. In piu' dietro di
-- te spuntano due pali con il FILO DA STENDERE e la canottiera appesa: "TIRA... TIRA...". Il filo si tende
-- all'indietro come una fionda (il cerchio sul nemico avvisa) e "TWANG!": la canottiera parte a razzo e gli
-- si stampa addosso, "SPLAF!", lui gira a vuoto senza vedere niente. Poi sventola come una vela: "FFFLAP!", e via col vento.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local GREY = Color3.fromRGB(190, 190, 195)
	local WOOD = Color3.fromRGB(150, 110, 70)
	local ROPE = Color3.fromRGB(230, 220, 200)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or WHITE
		local c2 = item.colors[2] or GREY
		local c = G.fxColor(item.fx, c2)
		local O = S.ground(G.pos(u))
		local P0 = S.ground(G.pos(e))
		local d = G.flatDir(O, P0)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local B = O - d * 2.5
		local poleA = S.part({ size = Vector3.new(0.4, 6, 0.4), cf = CFrame.new(B + side * 3.5 + UP * 3), color = WOOD, mat = "Wood", life = L })
		local poleB = S.part({ size = Vector3.new(0.4, 6, 0.4), cf = CFrame.new(B - side * 3.5 + UP * 3), color = WOOD, mat = "Wood", life = L })
		local ropeA = S.part({ size = Vector3.new(0.12, 0.12, 1), color = ROPE, mat = "Fabric", life = L })
		local ropeB = S.part({ size = Vector3.new(0.12, 0.12, 1), color = ROPE, mat = "Fabric", life = L })
		local shirt = S.part({ size = Vector3.new(2, 2.4, 0.3), color = c1, mat = "Fabric", life = L })
		local strapL = S.part({ size = Vector3.new(0.35, 0.8, 0.3), color = c1, mat = "Fabric", life = L })
		local strapR = S.part({ size = Vector3.new(0.35, 0.8, 0.3), color = c1, mat = "Fabric", life = L })
		local hem = S.part({ size = Vector3.new(2.05, 0.3, 0.35), color = c2, mat = "Fabric", life = L })
		local st = { pos = B + UP * 5.6, flap = 0, free = false }
		local topA, topB = B + side * 3.5 + UP * 5.9, B - side * 3.5 + UP * 5.9
		S.loop(function(dt, t)
			if not shirt.Parent then
				return false
			end
			local cf = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(math.sin(t * 25) * st.flap, 0, 0)
			shirt.CFrame = cf * CFrame.new(0, -1.2, 0)
			strapL.CFrame = cf * CFrame.new(-0.65, 0.3, 0)
			strapR.CFrame = cf * CFrame.new(0.65, 0.3, 0)
			hem.CFrame = cf * CFrame.new(0, -2.35, 0)
			local tie = st.free and topA or st.pos
			local tie2 = st.free and topB or st.pos
			ropeA.Size = Vector3.new(0.12, 0.12, math.max(0.2, (tie - topA).Magnitude + (st.free and 7 or 0)))
			ropeA.CFrame = st.free and CFrame.lookAt((topA + topB) / 2, topB) or CFrame.lookAt((topA + tie) / 2, tie)
			ropeB.Transparency = st.free and 1 or 0
			ropeB.Size = Vector3.new(0.12, 0.12, math.max(0.2, (tie2 - topB).Magnitude))
			ropeB.CFrame = CFrame.lookAt((topB + tie2) / 2, tie2)
			return true
		end, L)
		S.say(u.root, "TIRA... TIRA...", c2, 1)
		S.anim(0.9, function(a)
			st.pos = (B + UP * 5.6):Lerp(B - d * 4 + UP * 5, S.ease.out(a))
		end)
		G.after(0.45, function()
			if not (u.alive and e.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			S.warn(P, 3.5, 0.75, c)
			G.after(0.65, function()
				if not u.alive then
					return
				end
				S.show("label", topA:Lerp(topB, 0.5) + UP * 2, { tx = "TWANG!", c = c1, size = 1.1 })
				st.free = true
				st.flap = 0.3
				local from = st.pos
				S.anim(0.35, function(a)
					st.pos = from:Lerp(P + UP * 4.5, a) + UP * (3 * 4 * a * (1 - a))
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 7, { tx = "SPLAF!", c = c1, size = 1.2 })
					local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = bag })
					for i = 1, #list do
						S.status(list[i].u, "confuse", 1.4)
					end
					S.warn(P, 3.5, 0.75, c)
					st.flap = 0.6
					G.after(0.75, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "FFFLAP!", c = c2, size = 1.3 })
						S.fx("cone", { c = c1, dir = d, from = P, range = 10 })
						S.hit(u, P, 3.5, 8 * k, { knock = 42, up = 12, fx = item.fx, bag = bag })
						local p0 = st.pos
						S.anim(0.5, function(a)
							st.pos = p0 + d * 12 * a + UP * 6 * a
						end)
						for _, p in ipairs({ shirt, strapL, strapR, hem, poleA, poleB, ropeA, ropeB }) do
							if p.Parent then
								S.fade(p, 0.5)
							end
						end
					end, "canottiera vela")
				end)
			end, "canottiera fionda")
		end, "canottiera mira")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "canottiera")
		end,
	}
end
