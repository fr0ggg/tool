-- LUCI STROBOSCOPICHE (stella M, aura): i lampi che confondono chi ti sta vicino restano. In piu' sopra il
-- nemico cala un traliccio da discoteca con quattro faretti: "FERMI COSI'!". I faretti scattano piano, uno
-- alla volta, e a ogni lampo accanto a lui resta una SAGOMA colorata nella sua posa: "CLIC!". Alla terza,
-- "TUTTI IN POSA!": le tre sagome gli saltano addosso insieme e lo lasciano tutto confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TRUSS = Color3.fromRGB(70, 70, 80)
	local OFF_C = Color3.fromRGB(55, 55, 65)
	local COLS = { Color3.fromRGB(80, 160, 255), Color3.fromRGB(255, 90, 200), Color3.fromRGB(120, 255, 140) }
	local ARM = { 2.6, 1.5, 0.5 }

	local function strobe(ps, item)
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
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 255)
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 140, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.6
		local OFF = { side * -3.4, d * 3.4, side * 3.4, d * -3.4 }
		local st = { y = 24 }
		local bars = {
			S.part({ size = Vector3.new(7.4, 0.4, 0.4), color = TRUSS, mat = "Metal", life = L }),
			S.part({ size = Vector3.new(0.4, 0.4, 7.4), color = TRUSS, mat = "Metal", life = L }),
		}
		local lamps = {}
		for i = 1, 4 do
			lamps[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = OFF_C, neon = true, life = L })
		end
		S.loop(function()
			if not bars[1].Parent then
				return false
			end
			local T = P + UP * st.y
			bars[1].CFrame = S.face(T, d)
			bars[2].CFrame = S.face(T, d)
			for i = 1, 4 do
				lamps[i].CFrame = CFrame.new(T + OFF[i] - UP * 0.7)
			end
			return true
		end, L)
		local ghosts = {}
		-- un lampo: piccolo, lento e solo sopra il nemico (niente lampi a tutto schermo)
		local function flash(i)
			if not (u.alive and lamps[i].Parent) then
				return
			end
			local lp = lamps[i]
			lp.Color = cW
			G.after(0.3, function()
				if lp.Parent then
					lp.Color = OFF_C
				end
			end, "strobo spento")
			local from = lp.Position
			local len = (from - P).Magnitude
			S.part({ size = Vector3.new(0.9, 0.9, len), cf = CFrame.lookAt((from + P) / 2, P), color = cW, transp = 0.6, neon = true, life = 0.3 })
			local gp = P + OFF[i]
			local cf = S.face(gp + UP * 2, G.flatDir(gp, P))
			ghosts[i] = {
				S.part({ size = Vector3.new(1.6, 2.8, 0.5), cf = cf, color = COLS[i], neon = true, transp = 0.35, life = L }),
				S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), cf = cf * CFrame.new(0, 2.1, 0), color = COLS[i], neon = true, transp = 0.35, life = L }),
				S.part({ size = Vector3.new(0.45, 2.2, 0.45), cf = cf * CFrame.new(0.8, 1.1, 0) * CFrame.Angles(0, 0, -ARM[i]) * CFrame.new(0, 1, 0), color = COLS[i], neon = true, transp = 0.35, life = L }),
				off = OFF[i],
			}
			S.show("label", gp + UP * 5.5, { tx = "CLIC!", c = COLS[i], size = 0.8 })
			S.hit(u, P, 4, 2 * k, { knock = 0, stun = 0.25, fx = item.fx, bag = bag })
		end
		S.say(P + UP * 8, "FERMI COSI'!", c, 0.8)
		S.warn(P, 4, 0.8, c)
		S.anim(0.6, function(a)
			st.y = 24 - 13 * S.ease.out(a)
		end)
		S.seq({
			{ 0.8, function()
				flash(1)
				S.warn(P, 4, 0.6, c)
			end },
			{ 1.4, function()
				flash(2)
				S.warn(P, 4, 0.6, c)
			end },
			{ 2.0, function()
				flash(3)
				S.warn(P, 4.5, 0.65, c)
				S.say(P + UP * 9, "TUTTI IN POSA!", cW, 0.7)
			end },
			{ 2.4, function()
				for i = 1, 3 do
					local g = ghosts[i]
					if g then
						local starts = { g[1].CFrame, g[2].CFrame, g[3].CFrame }
						S.anim(0.25, function(a)
							for j = 1, 3 do
								if g[j].Parent then
									g[j].CFrame = starts[j] - g.off * (a * a)
								end
							end
						end)
					end
				end
			end },
			{ 2.65, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "FLASH!", c = cW, size = 1.3 })
				S.show("sparkle", P + UP * 3, { c = c, n = 10 })
				local _, list = S.hit(u, P, 4.5, 6 * k, { knock = 16, up = 6, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.5)
				end
			end },
			{ 2.9, function()
				for i = 1, 3 do
					local g = ghosts[i]
					if g then
						for j = 1, 3 do
							S.fade(g[j], 0.4)
						end
					end
				end
				S.anim(0.5, function(a)
					st.y = 11 + 16 * a
				end)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				strobe(ps, item)
			end, "luci_strobo")
		end,
	}
end
