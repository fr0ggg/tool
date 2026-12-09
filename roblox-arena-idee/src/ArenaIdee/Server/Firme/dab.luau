-- DAB (stella E, potere aura): fai il dab e il braccio lascia una scia luminosa a diagonale. Attorno a te
-- si accende un cerchio (prima l'avviso): per 4 s chi ci entra e' costretto a copiare la posa per 1 s,
-- fermo con la sua scia storta e il gomito in faccia ("NON RIESCO A NON FARLO!"). Ogni nemico ci casca
-- una volta sola, e prima vede "?!" sopra la testa. Alla fine una pioggia di coriandoli conta i dab copiati.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(80, 220, 255)
	local PINK = Color3.fromRGB(255, 90, 200)

	-- una scia a diagonale (braccio teso in alto da un lato, gomito davanti alla faccia dall'altro)
	local function streak(pos, fwd, c, life)
		local side = Vector3.new(-fwd.Z, 0, fwd.X)
		local a = pos + UP * 1.2 - side * 1.6 - fwd * 0.2
		local b = pos + UP * 3.4 + side * 1.8
		local p = S.part({ size = Vector3.new(0.35, 0.35, (b - a).Magnitude), color = c, neon = true, transp = 0.2, cf = CFrame.lookAt((a + b) / 2, b), life = life })
		S.fade(p, life)
		return p
	end

	return {
		route = "power",
		onUse = function(ps, item)
			local u = ps.unit
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local bag = { item = item }
			local c = G.fxColor(item.fx, (item.colors or {})[2] or CYAN)
			local R = 15 * math.clamp(item.size or 1, 0.8, 1.5)
			streak(G.pos(u), S.dir(u), c, 1.2)
			S.say(u.model, "DAB!", c, 0.9)
			S.show("sparkle", u, { c = c, n = 8 })
			S.warn(S.ground(G.pos(u)), R, 0.6, c)
			local caught = {}
			local copies = 0
			S.loop(function(dt, t)
				if not (u.alive and u.root) then
					return false
				end
				if t < 0.6 then
					return true
				end
				local me = S.ground(G.pos(u))
				if math.floor(t * 2) ~= math.floor((t - dt) * 2) then
					S.show("ring", me, { c = c, r = R, n = 1 })
				end
				local list = S.targets(u.team, me, R)
				for j = 1, #list do
					local v = list[j].u
					if not caught[v] then
						-- avviso "?!" sopra la testa: la posa scatta 0,5 s dopo se e' ancora nel cerchio
						caught[v] = true
						S.show("glyphs", v, { tx = "?!", c = PINK, n = 3, mode = "rise", dur = 0.5 })
						G.after(0.5, function()
							if not (u.alive and v.alive) then
								return
							end
							local vp = G.pos(v)
							local here = S.ground(G.pos(u))
							if Vector3.new(vp.X - here.X, 0, vp.Z - here.Z).Magnitude > R + 2 then
								return
							end
							S.hitOne(u, v, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = bag })
							streak(vp - UP * 1.5, G.flatDir(vp, here), PINK, 1.2)
							S.show("label", vp + UP * 3.5, { tx = "DAB!", c = PINK })
							copies = copies + 1
							if v.model then
								S.say(v.model, "NON RIESCO A NON FARLO!", PINK, 1)
							end
						end, "firma dab")
					end
				end
				return t < 4.6
			end, 5)
			-- finale: coriandoli, tanti quanti i dab copiati
			G.after(4.7, function()
				if not (u.alive and u.root) then
					return
				end
				local n = copies
				S.show("confetti", u, { c = c, c2 = PINK, n = 20 + n * 10 })
				S.say(u.model, (n > 0) and ("DAB x" .. tostring(n + 1) .. "!") or "DAB!", c, 1)
				streak(G.pos(u), S.dir(u), c, 0.8)
			end, "firma dab")
		end,
	}
end
