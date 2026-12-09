-- PASSAPORTO (stella K, shield): documenti in regola, e i colpi tornano al mittente come sempre. In piu'
-- accanto al nemico atterra il TABELLONE DELLE PARTENZE: le palette girano tutte insieme, "CLAC-CLAC-
-- CLAC-CLAC!", e si fermano su "PARTENZA: ADESSO!" (il cerchio e' l'avviso). Poi le palette si staccano a
-- due a due e gli volano addosso, "FLAP! FLAP! FLAP!", e il tabellone vuoto lo spinge via: "IMBARCO CHIUSO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOARD = Color3.fromRGB(30, 32, 40)
	local FLAP = Color3.fromRGB(240, 235, 215)
	local NF = 6

	local function board(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cB = item.colors[1] or Color3.fromRGB(120, 25, 40)
		local cG = item.colors[2] or Color3.fromRGB(225, 185, 70)
		local c = G.fxColor(item.fx, cG)
		G.after(0.25, function()
			if not (u.alive and u.root) then
				return
			end
			local e = S.enemy(u, 45)
			local P = S.ground(e and G.pos(e) or S.front(u, 14, ps.aim))
			local d = G.flatDir(G.pos(u), P)
			if d.Magnitude < 0.1 then
				d = S.dir(u, ps.aim)
			end
			local side = Vector3.new(-d.Z, 0, d.X)
			local Bp = P + side * 5
			local L = 3.2
			local panel = S.part({ size = Vector3.new(7, 3.4, 0.5), color = BOARD, life = L })
			local legA = S.part({ size = Vector3.new(0.4, 3, 0.4), color = cB, life = L })
			local legB = S.part({ size = Vector3.new(0.4, 3, 0.4), color = cB, life = L })
			local flaps = {}
			for i = 1, NF do
				flaps[i] = { p = S.part({ size = Vector3.new(0.9, 1.2, 0.12), color = FLAP, life = L }), free = false }
			end
			-- y: discesa del tabellone; spin: palette che girano
			local st = { y = 18, spin = 0, stop = false }
			local look = -side
			S.loop(function(dt, t)
				if not panel.Parent then
					return false
				end
				local bc = CFrame.lookAt(Bp + UP * (4.8 + st.y), Bp + UP * (4.8 + st.y) + look)
				panel.CFrame = bc
				legA.CFrame = bc * CFrame.new(-2.6, -3, 0)
				legB.CFrame = bc * CFrame.new(2.6, -3, 0)
				if not st.stop then
					st.spin = st.spin + dt * 30
				end
				for i = 1, NF do
					local f = flaps[i]
					if not f.free then
						local col = (i - 1) % 3
						local row = math.floor((i - 1) / 3)
						local rot = st.stop and 0 or (st.spin + i)
						f.p.CFrame = bc * CFrame.new((col - 1) * 1.6, 0.7 - row * 1.5, -0.35) * CFrame.Angles(rot, 0, 0)
					end
				end
				return t < L - 0.05
			end, L)
			S.anim(0.3, function(a)
				st.y = 18 * (1 - a * a)
			end, function()
				S.fx("thud", { pos = Bp, r = 2.5 })
			end)
			S.say(Bp + UP * 8, "CLAC-CLAC-CLAC-CLAC!", cG, 0.7)
			S.warn(P, 3.2, 1.2, c)
			local seen = {}
			S.seq({
				{ 0.9, function()
					st.stop = true
					S.show("label", Bp + UP * 8, { tx = "PARTENZA: ADESSO!", c = cG, size = 1 })
				end },
				-- le palette volano via a coppie
				{ 1.2, function()
					for j = 1, 3 do
						G.after((j - 1) * 0.3, function()
							if not u.alive then
								return
							end
							for m = 0, 1 do
								local f = flaps[j + m * 3]
								f.free = true
								S.fly(f.p, f.p.Position, P + UP * 2 + side * (m - 0.5), 0.25, 1.5, function()
									S.fade(f.p, 0.2)
								end)
							end
							G.after(0.25, function()
								if u.alive then
									S.say(P + UP * 4, "FLAP!", FLAP, 0.3)
									S.hit(u, P, 3.2, 3 * k, { knock = 6, fx = item.fx, bag = bag })
								end
							end, "passaporto")
						end, "passaporto")
					end
				end },
				{ 1.9, function()
					S.warn(P, 4, 0.6, c)
					S.say(panel, "IMBARCO CHIUSO!", cB, 0.6)
				end },
				{ 2.5, function()
					if not u.alive then
						return
					end
					local from = Bp
					S.anim(0.15, function(a)
						Bp = from - side * 2 * a
					end)
					S.show("label", P + UP * 6, { tx = "PARTITO!", c = cG, size = 1.3 })
					S.hit(u, Bp, 4.5, 6 * k, { knock = 35, up = 10, fx = item.fx, bag = bag })
				end },
				{ 2.75, function()
					S.fade(panel, 0.3)
					S.fade(legA, 0.3)
					S.fade(legB, 0.3)
				end },
			})
		end, "passaporto")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			board(ps, item)
		end,
	}
end
