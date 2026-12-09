-- PELUCCHI (stella R, aura): la nuvola di lanugine che rallenta e confonde resta. In piu' accanto al nemico
-- sale dal pavimento il FILTRO DELL'ASCIUGATRICE gigante, tutto ricoperto da uno strato di pelucchi:
-- "TROPPI PELUCCHI!". Lo strato si stacca come una coperta (il cerchio avvisa) e lo avvolge stretto stretto:
-- "INFAGOTTATO!". Lui fa "CHE CALDINO..." tra i fiocchetti, poi la coperta si srotola di colpo e lo fa girare come una
-- trottola fuori dal rotolo: "SROTOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local FRAME = Color3.fromRGB(110, 110, 120)
	local MESH = Color3.fromRGB(60, 60, 68)

	local function lint(ps, item)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 50)
		if not (e and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cL = item.colors[1] or Color3.fromRGB(205, 205, 210)
		local cV = item.colors[2] or Color3.fromRGB(200, 170, 230)
		local c = G.fxColor(item.fx, cV)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = P + d * 5
		local L = 3.6
		local V = CFrame.Angles(0, 0, math.pi / 2)
		local frame = S.part({ size = Vector3.new(5.2, 0.1, 0.5), color = FRAME, mat = "Metal", life = L })
		local mesh = S.part({ size = Vector3.new(4.4, 0.1, 0.3), color = MESH, mat = "DiamondPlate", life = L })
		local felt = S.part({ size = Vector3.new(4.2, 0.1, 0.4), color = cL, mat = "Fabric", life = L })
		local roll = S.part({ shape = "Cylinder", size = Vector3.new(5, 4.4, 4.4), color = cL, mat = "Fabric", transp = 1, life = L })
		local band = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 4.6, 4.6), color = cV, mat = "Fabric", transp = 1, life = L })
		local tail = S.part({ size = Vector3.new(4.2, 0.3, 0.1), color = cL, mat = "Fabric", transp = 1, life = L })
		-- st.rise: il filtro sale; st.spin: giro del rotolo; st.out: quanto si e' srotolato
		local st = { rise = 0, spin = 0, spd = 0, out = 0 }
		S.loop(function(dt, t)
			if not frame.Parent then
				return false
			end
			local h = 7 * st.rise
			local cf = CFrame.lookAt(F + UP * (h / 2), F + UP * (h / 2) - d)
			frame.Size = Vector3.new(5.2, h + 0.1, 0.5)
			frame.CFrame = cf
			mesh.Size = Vector3.new(4.4, math.max(0.1, h - 0.8), 0.3)
			mesh.CFrame = cf * CFrame.new(0, 0, -0.15)
			if felt.Transparency < 1 then
				felt.Size = Vector3.new(4.2, math.max(0.1, h - 1), 0.4)
				felt.CFrame = cf * CFrame.new(0, 0, -0.4)
			end
			st.spin = st.spin + st.spd * dt
			local rc = CFrame.new(P + UP * 2.5) * CFrame.Angles(0, st.spin, 0)
			local s = 1 - 0.6 * st.out
			roll.Size = Vector3.new(5 * s, 4.4 * s, 4.4 * s)
			roll.CFrame = rc * V
			band.CFrame = rc * CFrame.new(0, 0.6, 0) * V
			if st.out > 0 then
				local len = 12 * st.out
				tail.Size = Vector3.new(4.2, 0.3, len)
				tail.CFrame = CFrame.lookAt(P + UP * 0.2, P + UP * 0.2 + d) * CFrame.new(0, 0, -len / 2)
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(F + UP * 9, "TROPPI PELUCCHI!", cV, 0.7)
		S.warn(P, 3.4, 0.7, c)
		S.seq({
			-- lo strato di pelucchi si stacca e vola sul nemico
			{ 0.45, function()
				felt.Transparency = 1
				local sheet = S.part({ size = Vector3.new(4.2, 5.5, 0.4), color = cL, mat = "Fabric", life = 0.5 })
				S.fly(sheet, F + UP * 3.5, P + UP * 2.5, 0.3, 3, function()
					S.remove(sheet)
				end, 1)
			end },
			{ 0.75, function()
				roll.Transparency = 0
				band.Transparency = 0
				S.show("label", P + UP * 6.5, { tx = "INFAGOTTATO!", c = cV, size = 1 })
				if u.alive then
					S.hit(u, P, 3.4, 4 * k, { knock = 0, stun = 1.5, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				S.say(P + UP * 6, "CHE CALDINO...", cV, 0.6)
				S.show("smoke", P + UP * 4.5, { c = cL, n = 6 })
				st.spd = 3
				if u.alive then
					local n, list = S.hit(u, P, 3.4, 2 * k, { knock = 0, fx = item.fx, bag = bag })
					for i = 1, n do
						S.status(list[i].u, "confuse", 1.6)
					end
				end
			end },
			{ 1.6, function()
				S.warn(P, 3.6, 0.7, c)
				S.say(P + UP * 7, "E ORA...", cL, 0.5)
			end },
			{ 2.3, function()
				tail.Transparency = 0
				S.anim(0.35, function(a)
					st.out = S.ease.out(a)
					st.spd = 3 + 30 * (1 - a)
				end)
				S.show("label", P + UP * 6, { tx = "SROTOLA!", c = cV, size = 1.3 })
				S.show("smoke", P + UP * 2, { c = cL, n = 5 })
				if u.alive then
					local n, list = S.hit(u, P, 3.6, 8 * k, { knock = 34, up = 10, fx = item.fx, bag = bag })
					for i = 1, n do
						S.status(list[i].u, "confuse", 1)
					end
				end
			end },
			{ 2.9, function()
				for _, p in ipairs({ frame, mesh, felt, roll, band, tail }) do
					S.fade(p, 0.4)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				lint(ps, item)
			end, "pelucchi")
		end,
	}
end
