-- DOTTORE (stella C): il dottore ti segue e ti cura come sempre. In piu' ha la sua VISITA LAMPO:
-- alza la mano e una luce verde a croce si accende sopra di te e ti cura ("RESPIRA!"). Poi tira
-- fuori un cerotto gigante, lo srotola con due strappi ("UN CEROTTO E PASSA!") e lo lancia ad arco:
-- dove cadra' c'e' un cerchio bianco con la croce. Il cerotto si appiccica di piatto sul nemico,
-- che resta incollato al terreno per un attimo, e poi si stacca con uno "STRAP!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(90, 255, 140)
	local SKIN = Color3.fromRGB(235, 195, 150)
	local PAD = Color3.fromRGB(250, 250, 250)

	local function okM(me)
		return me and me.alive and me.model and me.model.Parent
	end

	-- croce di luce verde (due barre) sopra una posizione
	local function cross(pos, s, life)
		local a = S.part({ size = Vector3.new(s, s * 0.3, 0.2), pos = pos, color = GREEN, neon = true, transp = 0.2, life = life })
		local b = S.part({ size = Vector3.new(s * 0.3, s, 0.2), pos = pos, color = GREEN, neon = true, transp = 0.2, life = life })
		return a, b
	end

	local function visit(me, t, rec)
		local model = me.model
		if not (okM(me) and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, GREEN)
		S.hold(me, 2.4)
		me.facing = G.flatDir(me.pos, G.pos(t))

		-- 1) luce verde a croce su chi l'ha chiamato
		local o = S.owner(rec)
		S.pose(model, "ArmL", CFrame.Angles(math.rad(150), 0, 0), 0.2)
		if o and o.alive then
			local a, b = cross(G.pos(o) + UP * 6, 2.4, 1.2)
			S.show("beamto", G.pos(o), { c = GREEN, from = me.pos + UP * (S.height(model) * 0.9), size = 0.5, dur = 0.8 })
			S.anim(1, function(x)
				if a.Parent and o.alive then
					local p = G.pos(o) + UP * (6 - 2 * x)
					local cf = CFrame.new(p) * CFrame.Angles(0, x * math.pi * 2, 0)
					a.CFrame = cf
					b.CFrame = cf
					a.Transparency = 0.2 + 0.8 * x
					b.Transparency = 0.2 + 0.8 * x
				end
			end, function()
				S.remove(a)
				S.remove(b)
				if o.alive and S.alive(rec) then
					G.heal(o, 6)
					S.show("sparkle", o.model, { c = GREEN, n = 8 })
				end
			end)
			S.say(o.model, "RESPIRA!", GREEN, 0.8)
		end

		-- 2) srotola il cerotto gigante (due strappi)
		local tape = S.part({ size = Vector3.new(1.2, 0.15, 0.6), color = SKIN, mat = "Fabric", life = 3 })
		local pad = S.part({ size = Vector3.new(0.6, 0.18, 0.5), color = PAD, mat = "Fabric", life = 3 })
		local st = { len = 0.6, fly = false }
		local function place(cf)
			tape.Size = Vector3.new(1.6, 0.15, st.len)
			tape.CFrame = cf
			pad.Size = Vector3.new(1.3, 0.2, st.len * 0.35)
			pad.CFrame = cf
		end
		S.loop(function(dt, tt)
			if not tape.Parent or st.fly or tt > 1.1 then
				return false
			end
			if not okM(me) then
				S.remove(tape)
				S.remove(pad)
				return false
			end
			local f = me.facing or Vector3.new(0, 0, -1)
			local p = me.pos + UP * (S.height(model) * 0.8) + f * 1.6
			place(CFrame.lookAt(p, p + f) * CFrame.Angles(math.rad(80), 0, 0))
			return true
		end, 1.2)
		S.seq({
			{ 0.3, function()
				st.len = 2
				S.say(model, "STRAP!", PAD, 0.4)
			end },
			{ 0.6, function()
				st.len = 4
				S.say(model, "UN CEROTTO E PASSA!", PAD, 0.9)
			end },
			-- 3) lancio ad arco: cerchio bianco con la croce dove cadra'
			{ 0.7, function()
				if not (okM(me) and S.alive(rec) and t.alive and tape.Parent) then
					S.remove(tape)
					S.remove(pad)
					return
				end
				local land = S.ground(G.pos(t))
				S.warn(land, 4, 0.8, PAD)
				local ga, gb = cross(land + UP * 0.15, 3, 0.9)
				ga.CFrame = CFrame.new(land + UP * 0.15) * CFrame.Angles(math.pi / 2, 0, 0)
				gb.CFrame = ga.CFrame
				st.fly = true
				S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.15)
				local from = tape.Position
				local face = me.facing or Vector3.new(0, 0, -1)
				S.anim(0.8, function(a)
					if tape.Parent then
						local p = from:Lerp(land + UP * 0.2, a) + UP * (7 * 4 * a * (1 - a))
						local cf = CFrame.lookAt(p, p + face) * CFrame.Angles(math.rad(80) * (1 - a), a * math.pi * 2, 0)
						place(cf)
					end
				end, function()
					S.pose(model, "ArmL", CFrame.new(), 0.2)
					S.pose(model, "ArmR", CFrame.new(), 0.2)
					if not (S.alive(rec) and tape.Parent) then
						S.remove(tape)
						S.remove(pad)
						return
					end
					place(CFrame.lookAt(land + UP * 0.1, land + UP * 0.1 + face))
					S.fx("thud", { pos = land, r = 3 })
					S.show("label", land + UP * 3, { tx = "SPLAT!", c = SKIN })
					local list = G.targets(me.team, land, 4)
					S.hit(me, land, 4, 5 * k, { knock = 0, fx = item.fx, bag = rec })
					for i = 1, #list do
						S.status(list[i].u, "glue", 1.5, 1, me)
					end
					-- si stacca
					S.seq({ { 1.6, function()
						if tape.Parent then
							S.say(land + UP * 2, "STRAP!", SKIN, 0.6)
							S.fly(tape, tape.Position, tape.Position + UP * 4, 0.4, 1)
							S.fade(tape, 0.4)
							S.fade(pad, 0.4)
						end
					end } })
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			S.say(u.model, "AVANTI IL PROSSIMO!", PAD, 1.2)
			u.special = {
				every = 6,
				range = 26,
				pause = 2,
				fn = function(me, t)
					return visit(me, t, rec)
				end,
			}
		end,
	}
end
