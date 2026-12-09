-- BAGAGLIO SMARRITO (stella P, summon): la valigia abbandonata che distrae i nemici resta. Appena arriva, da un
-- altoparlante su un palo: "DIN DON! VALIGIA SMARRITA!". Poi la valigia si stanca di aspettare e va a cercarsi
-- il padrone da sola: saltella verso il nemico, "SEI TU?... SEI TU?...", e all'ultimo balzo gli salta in
-- braccio: "TROVATO!" (resta incollato). Il coperchio si spalanca dalla gioia, "ABBRACCIONE!", e lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(70, 120, 220)
	local HEART = Color3.fromRGB(255, 110, 150)

	local function seek(me, t, rec)
		if not (t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or BLUE
		local c = G.fxColor(item.fx, cB)
		local start = me.pos
		local P = S.ground(G.pos(t))
		local d = G.flatDir(start, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local dist = math.max(0, (Vector3.new(P.X, 0, P.Z) - Vector3.new(start.X, 0, start.Z)).Magnitude - 2.5)
		S.hold(me, 2.6)
		me.facing = d
		S.show("glyphs", G.pos(me) + UP * 4, { tx = "?", c = c, n = 4, dur = 0.8 })
		-- tre saltelli verso il nemico
		local texts = { "SEI TU?", "SEI TU?...", "TROVATO!" }
		for i = 1, 3 do
			S.seq({
				{ (i - 1) * 0.42, function()
					if not me.alive then
						return
					end
					local a0 = start + d * dist * (i - 1) / 3
					local a1 = start + d * dist * i / 3
					S.say(me.model, texts[i], (i == 3) and HEART or c, 0.4)
					S.anim(0.36, function(a)
						if me.alive then
							me.pos = S.ground(a0:Lerp(a1, a))
							me.hover = math.sin(a * math.pi) * (1.5 + i)
						end
					end, function()
						me.hover = 0
						S.show("smoke", S.ground(a1), { c = Color3.fromRGB(200, 200, 200), n = 2 })
					end)
				end },
			})
		end
		S.warn(P, 3.8, 1.25, HEART)
		local lid
		if me.model and me.model.Parent then
			local h = S.height(me.model)
			lid = S.lid(me.model, { size = Vector3.new(h * 0.9, 0.3, h * 0.35), pos = Vector3.new(0, h * 0.55, 0), color = c, hinge = Vector3.new(0, 0, h * 0.17) })
		end
		S.seq({
			{ 1.25, function()
				if not (me.alive and t.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "MAMMA!", c = HEART, size = 1.1 })
				S.show("confetti", P + UP * 3, { c = HEART, c2 = c, n = 10 })
				local n, list = S.hit(me, P, 3.8, 5 * k, { knock = 0, fx = item.fx, bag = rec })
				for j = 1, #list do
					S.status(list[j].u, "glue", 1.2)
				end
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 1.95, function()
				if not me.alive then
					return
				end
				if lid then
					lid:open(0.25, 120)
				end
				S.show("label", P + UP * 7, { tx = "ABBRACCIONE!", c = c, size = 1.3 })
				S.show("props", P + UP * 2, { c = HEART, n = 8, mode = "ball" })
				S.hit(me, P, 4.5, 7 * k, { knock = 20, up = 8, fx = item.fx, bag = rec })
			end },
			{ 2.5, function()
				if lid then
					lid:close(0.3)
				end
				S.release(me)
			end },
			{ 2.9, function()
				if lid and lid.part then
					S.remove(lid.part)
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			local me = rec.units and rec.units[1]
			if not (me and me.alive) then
				return
			end
			local at = S.ground(me.pos) + Vector3.new(3, 0, 2)
			local pole = S.part({ size = Vector3.new(0.35, 5, 0.35), color = Color3.fromRGB(150, 150, 160), mat = "Metal", cf = CFrame.new(at + UP * 2.5), life = 3 })
			local horn = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.2, 1.2), color = Color3.fromRGB(230, 230, 235), cf = CFrame.new(at + UP * 5.2) * CFrame.Angles(0, 0, 0.3), life = 3 })
			S.say(horn, "DIN DON!", Color3.fromRGB(255, 220, 90), 0.6)
			G.after(0.7, function()
				if horn.Parent then
					S.say(horn, "VALIGIA SMARRITA!", Color3.fromRGB(255, 220, 90), 1.2)
				end
			end, "bagaglio_smarrito")
			G.after(2.4, function()
				S.fade(pole, 0.4)
				S.fade(horn, 0.4)
			end, "bagaglio_smarrito")
		end,
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 30,
				pause = 2.6,
				fn = function(me, t)
					return seek(me, t, rec)
				end,
			}
		end,
	}
end
