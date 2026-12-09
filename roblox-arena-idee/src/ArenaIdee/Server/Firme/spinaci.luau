-- SPINACI (stella J, buff): i colpi piu' forti restano. In piu' davanti a te salta il coperchio della
-- scatola di spinaci, "GNAM! FORZA!", e accanto al nemico sale da terra il MARTELLO DELLA FORZA delle feste:
-- una colonna con le tacche colorate e la campanella d'oro in cima, e il bersaglio rosso proprio sotto i
-- suoi piedi (il cerchio e' l'avviso). Dal cielo scende un pugnone di foglie verdi: "SBAM!", il disco
-- schizza su per la colonna fino in cima e "DING!": il suono della campanella stordisce chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SPINACH = Color3.fromRGB(40, 120, 40)
	local STEEL = Color3.fromRGB(200, 205, 210)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local BANDS = { Color3.fromRGB(80, 190, 90), Color3.fromRGB(250, 210, 60), Color3.fromRGB(240, 80, 60) }
	local FLAT = CFrame.Angles(0, 0, math.pi / 2)

	local function strength(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or SPINACH
		local cS = item.colors[2] or STEEL
		local c = G.fxColor(item.fx, cG)
		local d = S.dir(u, ps.aim)
		local side = Vector3.new(-d.Z, 0, d.X)
		local C = S.ground(G.pos(u) + d * 3 + side * 1.5)
		local can = S.prop("can", "tin", { cG, cS }, 1.8)
		S.place(can, CFrame.new(C + UP * 0.9))
		S.remove(can, 2.5)
		local okL, lid = pcall(S.lid, can, { size = Vector3.new(1.5, 0.15, 1.5), color = cS })
		G.after(0.15, function()
			if okL and lid then
				lid:open(0.25, 130)
			end
			S.show("props", C + UP * 2, { c = cG, n = 5, mode = "wedge" })
		end, "spinaci coperchio")
		S.say(u.model, "GNAM! FORZA!", cG, 0.6)
		G.after(0.35, function()
			local e = S.enemy(u, 45)
			if not (e and u.alive) then
				return
			end
			local P = S.ground(G.pos(e))
			local T = P + side * 2.6
			local L = 2.8
			local pole = S.part({ size = Vector3.new(0.8, 9, 0.8), color = Color3.fromRGB(240, 240, 235), life = L })
			local bands = {}
			for i = 1, 3 do
				bands[i] = S.part({ size = Vector3.new(0.9, 1.6, 0.9), color = BANDS[i], life = L })
			end
			local bell = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = GOLD, mat = "Metal", life = L })
			local puck = S.part({ size = Vector3.new(1.2, 0.5, 1.2), color = Color3.fromRGB(230, 50, 50), life = L })
			local pad = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 3, 3), color = Color3.fromRGB(230, 50, 50), life = L, cf = CFrame.new(P + UP * 0.15) * FLAT })
			local fist = S.part({ shape = "Ball", size = Vector3.new(3, 2.6, 3), color = cG, mat = "Grass", life = L })
			local cuff = S.part({ shape = "Cylinder", size = Vector3.new(2, 2, 2), color = cG, mat = "Grass", life = L })
			-- rise: colonna che sale; py: altezza del disco; fy: altezza del pugno
			local st = { rise = 0, py = 0.5, fy = 16 }
			S.loop(function()
				if not pole.Parent then
					return false
				end
				local base = T + UP * (-9 + 9 * st.rise)
				pole.CFrame = CFrame.new(base + UP * 4.5)
				for i = 1, 3 do
					bands[i].CFrame = CFrame.new(base + UP * (1.5 + i * 2))
				end
				bell.CFrame = CFrame.new(base + UP * 9.6)
				puck.CFrame = CFrame.new(base + UP * st.py - side * 0.7)
				fist.CFrame = CFrame.new(P + UP * st.fy)
				cuff.CFrame = CFrame.new(P + UP * (st.fy + 2)) * CFrame.Angles(0, 0, math.pi / 2)
				return true
			end, L)
			S.anim(0.35, function(a)
				st.rise = S.ease.back(a)
			end)
			S.show("label", T + UP * 11, { tx = "PROVA DI FORZA!", c = GOLD, size = 1 })
			S.warn(P, 3.2, 1.05, c)
			S.seq({
				{ 0.55, function()
					S.anim(0.5, function(a)
						st.fy = 16 - 13.8 * a * a
					end)
				end },
				{ 1.05, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "SBAM!", c = cG, size = 1.3 })
					S.shake(P, 0.5)
					S.hit(u, P, 3.2, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = bag })
					S.warn(T, 6, 0.5, GOLD)
					S.anim(0.45, function(a)
						st.py = 0.5 + 8.4 * S.ease.out(a)
					end)
					S.anim(0.4, function(a)
						st.fy = 2.2 + 6 * a
					end)
				end },
				{ 1.55, function()
					if not u.alive then
						return
					end
					local top = T + UP * 9.6
					S.show("label", top + UP * 2, { tx = "DING!", c = GOLD, size = 1.4 })
					S.show("ring", top, { c = GOLD, r = 6 })
					S.show("sparkle", top, { c = GOLD, n = 10 })
					local _, list = S.hit(u, T, 6, 5 * k, { knock = 20, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.4, 1, u)
					end
					S.say(u.model, "CHE MUSCOLI!", cG, 0.6)
				end },
				{ 2.1, function()
					for _, p in ipairs({ pole, bell, puck, pad, fist, cuff, bands[1], bands[2], bands[3] }) do
						S.fade(p, 0.4)
					end
				end },
			})
		end, "spinaci")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			strength(ps, item)
		end,
	}
end
