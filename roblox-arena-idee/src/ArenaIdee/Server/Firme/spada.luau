-- SPADA (stella A): la spada cade dal cielo e si pianta a terra brillando. Trema, poi si strappa
-- via da sola girando a 360 gradi con un anello di luce e vola nella tua mano.
-- In mano: ogni 3 fendenti la lanci; vola dritta, infilza fino a 3 nemici in fila e torna da sola.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LIGHT = Color3.fromRGB(255, 245, 190)
	local sig = {}

	-- la spada in mano sparisce mentre quella lanciata vola (e riappare quando torna)
	local function heldVisible(ps, on)
		local m = ps.held
		if not (m and m.Parent) then
			return
		end
		for _, d in ipairs(m:GetDescendants()) do
			if d:IsA("BasePart") and d.Name ~= "Root" then
				if on then
					local t0 = d:GetAttribute("SpadaT")
					if t0 ~= nil then
						d.Transparency = t0
						d:SetAttribute("SpadaT", nil)
					end
				else
					if d:GetAttribute("SpadaT") == nil then
						d:SetAttribute("SpadaT", d.Transparency)
					end
					d.Transparency = 1
				end
			end
		end
	end

	-- CFrame della lama distesa in avanti (la ricetta disegna la lama in piedi, elsa in basso)
	local function lying(pos, dir, roll)
		return CFrame.lookAt(pos, pos + dir) * CFrame.Angles(0, 0, roll or 0) * CFrame.Angles(-math.pi / 2, 0, 0)
	end

	-- lancio: avviso a terra 0,55 s, poi la lama vola, infilza fino a 3 nemici e torna
	local function throw(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) or w.flying then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or LIGHT)
		local from = u.root.Position + UP * 1.5
		local aim = ps.aim and ps.aim.pos
		local dir = aim and G.flatDir(from, aim) or S.dir(u)
		local reach = 34
		S.fx("line", { from = S.ground(from) + UP * 0.3, to = S.ground(from + dir * reach) + UP * 0.3, c = c, w = 2.2 })
		S.warn(S.ground(from + dir * reach * 0.5), 4, 0.55, c)
		S.say(u.model, "VAI, LAMA!", c, 0.8)
		w.flying = true
		S.seq({
			{ 0.55, function()
				if not (u.alive and u.root) then
					w.flying = nil
					return
				end
				local h = math.clamp((ps.heldHeight or item.height * item.size), 2.5, 7)
				local blade = S.model(item, { height = h })
				S.remove(blade, 2.5)
				heldVisible(ps, false)
				local start = u.root.Position + UP * 1.5
				local tip = start + dir * reach
				local done = {}
				local skewered = 0
				S.fx("swing", { model = u.model, c = c })
				-- andata: gira su se stessa e infilza
				local last = start
				S.anim(0.45, function(a)
					if not blade.Parent then
						return
					end
					local p = start:Lerp(tip, S.ease.out(a))
					S.place(blade, lying(p - dir * h * 0.5, dir, a * 18))
					-- controlla tutto il tratto percorso in questo fotogramma (la lama e' veloce)
					local seg = (p - last).Magnitude
					local steps = math.max(1, math.ceil(seg / 1.5))
					for j = 1, steps do
						if skewered < 3 then
							local q = last:Lerp(p, j / steps)
							local n, list = S.hit(u, q, 2.6, 8 * k, { knock = 35, stun = 0.5, fx = item.fx, skip = done, bag = w })
							for i = 1, #list do
								if not done[list[i].u] then
									done[list[i].u] = true
									skewered = skewered + 1
									S.fx("hit", { pos = G.pos(list[i].u), c = c })
								end
							end
							if n > 0 then
								S.say(q, skewered >= 3 and "TRIS!" or "INFILZATO!", c, 0.7)
							end
						end
					end
					last = p
				end, function()
					-- ritorno: torna alla mano, ovunque tu sia
					local back = S.cf(blade).Position
					S.anim(0.4, function(a)
						if not (blade.Parent and u.root) then
							return
						end
						local home = u.root.Position + UP * 1.5
						local p = back:Lerp(home, S.ease.inOut(a))
						S.place(blade, lying(p, G.flatDir(home, back), -a * 14))
					end, function()
						if blade.Parent then
							blade:Destroy()
						end
						w.flying = nil
						heldVisible(ps, true)
						if u.alive and u.model then
							S.fx("pop", { pos = u.root.Position + UP * 2, r = 2, c = c })
							S.say(u.model, "TORNATA!", c, 0.6)
						end
					end)
				end)
			end },
		})
	end

	-- entrata: cade, si pianta, trema, si strappa girando, vola in mano
	local function arrive(rec, spot, dir)
		local u = S.owner(rec)
		local ps = rec.ps
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, LIGHT)
		local h = math.clamp(item.height * item.size, 3, 8)
		local blade = S.model(item, { height = h })
		rec.model = blade
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local top = spot + UP * (h * 0.6)
		local planted = CFrame.new(top) * CFrame.Angles(math.pi, 0, 0) -- punta in giu'
		S.place(blade, planted + UP * 34)
		S.cine(u, {
			title = "LA LAMA TI SCEGLIE",
			c = c,
			shots = {
				{ from = spot + side * 6 + dir * 2 + UP * 1.5, at = top, t = 1.1, fov = 45 },
				{ from = G.pos(u) - dir * 5 + UP * 5, at = spot + UP * 2, t = 1.0, fov = 60 },
			},
		})
		-- 1) cade e si pianta
		S.anim(0.35, function(a)
			if blade.Parent then
				S.place(blade, planted + UP * (34 * (1 - a * a)))
			end
		end, function()
			S.fx("crater", { pos = spot, r = 3 })
			S.shake(spot, 1)
			S.say(top + UP * 2, "TUNK!", Color3.new(1, 1, 1), 0.7)
		end)
		-- alone che pulsa sull'elsa e cerchio di luce a terra
		local glow = S.part({ size = Vector3.new(2, 2, 2), shape = "Ball", color = c, neon = true, transp = 0.5, pos = top, life = 2 })
		local ring = S.part({ size = Vector3.new(0.2, 4, 4), cf = CFrame.new(spot + UP * 0.15) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = c, neon = true, transp = 0.4, life = 2.4 })
		S.anim(1.3, function(a)
			if glow.Parent then
				local s = 1.5 + math.abs(math.sin(a * 12)) * (1 + a * 2)
				glow.Size = Vector3.new(s, s, s)
			end
		end)
		S.seq({
			{ 0.4, function()
				S.say(blade, "ZING!", c, 0.8)
			end },
			-- 2) avviso: il cerchio dove girera' la lama (0,9 s prima)
			{ 0.5, function()
				if not S.alive(rec) then
					return
				end
				S.warn(spot, h + 3, 0.9, c)
				-- trema sempre di piu'
				S.anim(0.9, function(a)
					if blade.Parent then
						local wob = 0.1 + a * 0.4
						S.place(blade, planted + Vector3.new((math.random() - 0.5) * wob, 0, (math.random() - 0.5) * wob))
					end
				end)
			end },
			-- 3) si strappa via girando a 360 gradi con un anello di luce
			{ 1.4, function()
				if not (S.alive(rec) and blade.Parent) then
					return
				end
				S.fx("uproot", { pos = spot, r = 3 })
				local center = spot + UP * 2.5
				S.anim(0.5, function(a)
					if blade.Parent then
						local p = top:Lerp(center, math.min(1, a * 3))
						S.place(blade, CFrame.new(p) * CFrame.Angles(0, a * math.pi * 4, 0) * CFrame.Angles(-math.pi / 2, 0, 0))
					end
				end)
				S.fx("swing", { model = blade, arc = 360, spin = true, reach = h, c = c })
				S.fx("nova", { pos = spot, r = h + 3, c = c })
				S.hit(u, spot, h + 3, 10 * k, { knock = 50, fx = item.fx, bag = rec })
				S.remove(ring)
				local wave = S.part({ size = Vector3.new(0.3, 2, 2), cf = CFrame.new(center) * CFrame.Angles(0, 0, math.pi / 2), shape = "Cylinder", color = c, neon = true, transp = 0.2, life = 0.6 })
				S.anim(0.45, function(a)
					if wave.Parent then
						local d = 2 + (h + 3) * 2 * S.ease.out(a)
						wave.Size = Vector3.new(0.3, d, d)
						wave.Transparency = 0.2 + 0.8 * a
					end
				end)
			end },
			-- 4) vola in mano: da qui e' la tua arma
			{ 1.95, function()
				if not blade.Parent then
					return
				end
				if not (u and u.alive and u.root) then
					S.fade(blade, 0.4)
					return
				end
				S.fly(blade, S.cf(blade).Position, u.root.Position + UP * 1.5, 0.3, 3, function()
					if blade.Parent then
						blade:Destroy()
					end
					if u.alive and u.root and G.Ideas and G.Ideas.giveWeapon then
						G.Ideas.giveWeapon(ps, item, u.root.Position, sig)
						S.say(u.model, "IN GUARDIA!", c, 1)
					end
				end, 2)
			end },
		})
	end

	sig.route = "custom"
	sig.custom = function(rec, spot, dir)
		local u = S.owner(rec)
		rec.life = 3
		rec.expires = G.now() + 3
		arrive(rec, spot or S.front(u, 8), dir or S.dir(u))
	end
	sig.onUse = function(ps, item, w)
		if w and w.n and w.n % 3 == 0 then
			throw(ps, item, w)
		end
	end
	sig.onEnd = function(rec)
		if rec.model and rec.model.Parent then
			S.fade(rec.model, 0.3)
		end
	end
	return sig
end
