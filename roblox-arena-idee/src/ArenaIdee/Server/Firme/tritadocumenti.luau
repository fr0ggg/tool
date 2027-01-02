-- TRITADOCUMENTI (stella I, force): il risucchio resta. Al primo colpo e poi ogni tre, accanto al nemico sale
-- dal pavimento un tritadocumenti gigante che ha FAME DI FOGLI, e ogni foglio e' piu' grande del precedente:
-- "A4!", "A3!", "A1!". Li trita uno dopo l'altro e ogni volta spara addosso al nemico uno sbuffo di
-- coriandoli piu' grosso (il cerchio avvisa). Poi arriva il manifesto gigante: "A0!!". Il tritadocumenti
-- lo ingoia a fatica, "ZZZRRRT...", e spara una cannonata di coriandoli e stelle filanti che lo sbalza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BODY = Color3.fromRGB(60, 60, 70)
	local PAPER = Color3.fromRGB(250, 250, 240)
	local RED = Color3.fromRGB(230, 60, 50)
	-- i fogli: nome, larghezza, lunghezza, danno base, quando arriva il foglio (s)
	local SHEETS = {
		{ "A4!", 1.2, 1.7, 2, 0.5 },
		{ "A3!", 1.7, 2.4, 2, 1.0 },
		{ "A1!", 2.6, 3.6, 3, 1.5 },
		{ "A0!!", 3.8, 5.2, 8, 2.4 },
	}

	local function feed(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local cP = item.colors[2] or PAPER
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local M = S.ground(P + side * 6.5)
		local toP = G.flatDir(M, P)
		local L = 3.3
		local box = S.part({ size = Vector3.new(5, 4, 3), color = item.colors[1] or BODY, mat = "Metal", life = L })
		local slot = S.part({ size = Vector3.new(4.2, 0.3, 0.5), color = RED, neon = true, life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 0.7, 0.7), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = L })
		local st = { rise = 0, shake = 0, spin = 0, bulge = 0 }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			st.spin = st.spin + dt * (8 + 20 * st.shake)
			local base = M + UP * (2 - 4.2 * (1 - st.rise)) + toP * math.sin(t * 50) * 0.15 * st.shake
			local F = CFrame.lookAt(base, base + toP)
			box.Size = Vector3.new(5 + st.bulge, 4 + st.bulge * 0.5, 3 + st.bulge)
			box.CFrame = F
			slot.CFrame = F * CFrame.new(0, 2.05 + st.bulge * 0.25, 0.4)
			roll.CFrame = F * CFrame.new(0, 2.1 + st.bulge * 0.25, 0.8) * CFrame.Angles(st.spin, 0, 0)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(M + UP * 6, "FOGLI! FOGLI!", RED, 0.6)
		local mouth = M + UP * 4.3
		for i = 1, #SHEETS do
			local sh = SHEETS[i]
			local T = sh[5]
			local big = (i == #SHEETS)
			-- il foglio vola dalla tua parte fino alla fessura (e il cerchio avvisa)
			G.after(T - (big and 0.9 or 0.5), function()
				if not (u.alive and u.root and box.Parent) then
					return
				end
				local sheet = S.part({ size = Vector3.new(sh[2], 0.08, sh[3]), color = cP, life = 1.2 })
				S.say(sheet, sh[1], RED, 0.5)
				S.fly(sheet, u.root.Position + UP * 3, mouth + UP * (sh[3] * 0.5), big and 0.6 or 0.35, 3, function()
					S.anim(0.2, function(a)
						if sheet.Parent then
							local q = mouth + UP * (sh[3] * 0.5 * (1 - a))
							sheet.CFrame = CFrame.lookAt(q, q + toP) * CFrame.Angles(math.pi / 2, 0, 0)
						end
					end, function()
						S.remove(sheet)
					end)
				end)
				if e.alive then
					P = S.ground(G.pos(e))
				end
				S.warn(P, big and 4 or (2.4 + i * 0.3), big and 0.9 or 0.5, c)
				if big then
					st.shake = 1
					S.say(M + UP * 7, "ZZZRRRT...", PAPER, 0.8)
					S.anim(0.8, function(a)
						st.bulge = 1.2 * a
					end)
				end
			end, "trita foglio")
			-- triturato: sbuffo di coriandoli verso il nemico
			G.after(T, function()
				if not (u.alive and box.Parent) then
					return
				end
				S.fx("cone", { c = cP, dir = toP, from = mouth - UP * 1, range = 7 })
				if big then
					st.shake = 0
					S.anim(0.15, function(a)
						st.bulge = 1.2 * (1 - a)
					end)
					S.show("label", P + UP * 6, { tx = "CORIANDOLI!", c = RED, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = cP, c2 = RED, n = 30 })
					S.show("props", P + UP * 2, { c = cP, c2 = RED, n = 10 })
					S.hit(u, P, 4, sh[4] * k, { knock = 32, up = 12, stun = 0.4, fx = item.fx, bag = w })
				else
					S.show("label", P + UP * (4 + i * 0.5), { tx = "ZRRT!", c = cP, size = 0.6 + i * 0.15 })
					S.show("confetti", P + UP * 2, { c = cP, c2 = RED, n = 4 + i * 4 })
					S.hit(u, P, 2.4 + i * 0.3, sh[4] * k, { knock = 3 + i * 2, fx = item.fx, bag = w })
				end
			end, "trita sbuffo")
		end
		G.after(2.8, function()
			S.anim(0.4, function(a)
				st.rise = 1 - a
			end)
		end, "trita giu")
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			feed(ps, item, w)
		end,
	}
end
