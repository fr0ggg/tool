-- MENTA (stella Q, aura): il tuo alito fresco alla menta gela chi ti sta attorno, come sempre. In piu'
-- davanti al nemico spunta un rametto di menta e le sue foglie si aprono a VENTAGLIO gigante: "UN PO' D'ARIA?".
-- Prima sventolata, "FFFRESCO!": una crosta di brina gli sale dai piedi e lo gela (il cerchio avvisa).
-- Seconda sventolata, "CRIIIC!": la brina si spacca in mille foglioline e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(235, 250, 255)
	local MINT = Color3.fromRGB(90, 220, 170)
	local STEM = Color3.fromRGB(60, 140, 80)
	local NF = 5

	return {
		route = "power",
		onUse = function(ps, item, w)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local bag = { item = item }
			local k = S.mul(item)
			local cM = item.colors[1] or MINT
			local c = G.fxColor(item.fx, cM)
			G.after(0.2, function()
				if not u.alive then
					return
				end
				local e = S.enemy(u, 55)
				if not e then
					return
				end
				local P = S.ground(G.pos(e))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u, ps.aim)
				end
				local Q = P - d * 5.5
				local L = 3
				local stem = S.part({ size = Vector3.new(0.4, 1, 0.4), color = STEM, life = L })
				local leaves = {}
				for i = 1, NF do
					leaves[i] = S.part({ size = Vector3.new(1.6, 3.6, 0.2), color = (i % 2 == 0) and (item.colors[2] or STEM) or cM, mat = "Grass", life = L })
				end
				local frost = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 3.2, 3.2), color = WHITE, mat = "Ice", transp = 0.35, life = L })
				-- h: altezza del rametto; open: foglie aperte; wave: inclinazione verso il nemico; fr: altezza della brina
				local st = { h = 0.2, open = 0, wave = 0, fr = 0, frOn = true }
				S.loop(function(dt, t)
					if not stem.Parent then
						return false
					end
					stem.Size = Vector3.new(0.4, 3 * st.h + 0.1, 0.4)
					local F = CFrame.lookAt(Q + UP * 3 * st.h, Q + UP * 3 * st.h + d) * CFrame.Angles(-st.wave, 0, 0)
					stem.CFrame = CFrame.lookAt(Q + UP * 1.5 * st.h, Q + UP * 1.5 * st.h + d)
					for i = 1, NF do
						local a = ((i - 1) / (NF - 1) - 0.5) * 2 * 1.1 * st.open
						leaves[i].CFrame = F * CFrame.Angles(0, 0, a) * CFrame.new(0, 2 * st.h, 0)
					end
					if st.frOn then
						frost.Size = Vector3.new(st.fr * 6 + 0.1, 3.4, 3.4)
						frost.CFrame = CFrame.new(P + UP * (st.fr * 3)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					return u.alive
				end, L)
				S.anim(0.4, function(a)
					st.h = 0.2 + 0.8 * S.ease.back(a)
					st.open = a
				end)
				S.say(Q + UP * 6, "UN PO' D'ARIA?", cM, 0.6)
				S.warn(P, 4, 0.85, c)
				S.seq({
					{ 0.5, function()
						S.anim(0.4, function(a)
							st.wave = -0.5 * a
						end)
					end },
					{ 0.9, function()
						S.anim(0.18, function(a)
							st.wave = -0.5 + 1.2 * a
						end)
					end },
					{ 1.05, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 7, { tx = "FFFRESCO!", c = cM, size = 1.1 })
						S.fx("cone", { c = c, dir = d, from = Q + UP * 2, range = 8 })
						S.anim(0.35, function(a)
							st.fr = a
						end)
						S.hit(u, P, 4, 5 * k, { knock = 0, freeze = 1, fx = item.fx, bag = bag })
						S.warn(P, 5, 0.75, c)
						S.say(P + UP * 7.5, "BRRR...", WHITE, 0.6)
						S.anim(0.5, function(a)
							st.wave = 0.7 - 1.2 * a
						end)
					end },
					{ 1.6, function()
						S.anim(0.2, function(a)
							st.wave = -0.5 + 1.3 * a
						end)
					end },
					{ 1.8, function()
						if not u.alive then
							return
						end
						st.frOn = false
						S.remove(frost)
						S.show("label", P + UP * 7, { tx = "CRIIIC!", c = WHITE, size = 1.3 })
						S.show("confetti", P + UP * 3, { c = cM, c2 = WHITE, n = 18 })
						S.show("props", P + UP * 2, { mode = "cube", c = WHITE, n = 8, size = 0.4 })
						local _, list = S.hit(u, P, 5, 8 * k, { knock = 22, up = 6, fx = item.fx, bag = bag })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.5)
						end
					end },
					{ 2.3, function()
						S.say(Q + UP * 6, "CHE FRESCHEZZA!", cM, 0.6)
						S.fade(stem, 0.5)
						for i = 1, NF do
							S.fade(leaves[i], 0.5)
						end
					end },
				})
			end, "menta")
		end,
	}
end
