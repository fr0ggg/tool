-- TERIZINOSAURO (stella I, mischia): i tre graffi normali restano. Al primo colpo e poi ogni quarto,
-- dietro al nemico spuntano dal terreno tre artigli enormi a falce, lunghi come lui (le tre righe a terra
-- sono l'avviso). "VIENI QUI!": rastrellano il terreno fino a te e lo trascinano, con le foglie che
-- volano dappertutto. Il finale ricorda che il terizinosauro era vegetariano: "...SOLO INSALATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(90, 180, 60)

	local function rake(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(220, 160, 60))
		local bone = item.colors[1] or Color3.fromRGB(235, 225, 200)
		local e = S.enemy(u, 30)
		local O = S.ground(G.pos(u))
		local P = e and S.ground(G.pos(e)) or S.aim(u, ps.aim, 14)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local far = (P - O).Magnitude + 4
		local near = 3
		local Ls = math.clamp(5 * (item.size or 1), 4, 8)
		-- le tre righe d'avviso: da dietro al nemico fino a te
		for i = -1, 1 do
			S.part({ size = Vector3.new(0.35, 0.08, far - near), color = c, neon = true, transp = 0.35, life = 1.3,
				cf = S.face(O + d * ((far + near) / 2) + side * (i * 1.6) + UP * 0.05, d) })
		end
		S.warn(P, 3, 0.75, c)
		S.say(u.model, "VIENI QUI!", c, 0.7)
		local claws = {}
		for i = 1, 3 do
			claws[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, Ls, 1.6), color = bone, life = 2.2 })
		end
		local st = { y = -Ls, dist = far }
		local function put()
			local base = O + d * st.dist
			for i = 1, 3 do
				local cl = claws[i]
				if cl.Parent then
					cl.CFrame = S.face(base + side * ((i - 2) * 1.6) + UP * (st.y + Ls / 2), -d) * CFrame.Angles(math.rad(-25), 0, 0)
				end
			end
		end
		put()
		S.fx("uproot", { pos = O + d * far, r = 3 })
		S.anim(0.4, function(a)
			st.y = -Ls + Ls * 0.85 * S.ease.back(a)
			put()
		end)
		S.seq({
			{ 0.8, function()
				if not u.alive then
					return
				end
				local seen = {}
				S.anim(0.35, function(a)
					local prev = st.dist
					st.dist = far + (near - far) * S.ease.inOut(a)
					put()
					if u.alive then
						local A = O + d * (prev + 1) + UP * 1.5
						local B = O + d * st.dist + UP * 1.5
						local got = S.sweep(u, A, B, 2.8, 7 * k, { knock = 26, fx = item.fx, bag = w }, seen)
						if #got > 0 then
							S.show("label", B + UP * 4, { tx = "PRESO!", c = c, size = 0.9 })
						end
					end
				end, function()
					local tip = O + d * near + UP
					S.show("props", tip + UP, { mode = "wedge", c = LEAF, n = 10, size = 0.4 })
					S.show("confetti", tip, { c = LEAF, c2 = Color3.fromRGB(160, 220, 80) })
					for i = 1, 3 do
						S.fade(claws[i], 0.5)
					end
					if u.alive then
						S.say(u.model, "...SOLO INSALATA!", LEAF, 0.9)
					end
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.rakeBusy or 0) then
				return
			end
			w.rakeBusy = G.now() + 1.4
			rake(ps, item, w)
		end,
	}
end
