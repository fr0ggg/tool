-- ALLOSAURO (stella I, summon): il grande cacciatore morde come sempre. Ogni tanto si pianta, getta la
-- testa all'indietro e spalanca le fauci piu' di qualunque altro dinosauro: "AAAAAH...". Davanti a lui si
-- accende una striscia di cerchi. Poi cala la testa come un'ACCETTA: "CIAC!", un colpo che trapassa tutta
-- la fila e spacca il terreno. La crepa trema e scoppia in sassi che sbalzano chi ci e' rimasto sopra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CRACK = Color3.fromRGB(60, 45, 35)
	local ROCK = Color3.fromRGB(140, 120, 95)

	local function hatchet(me, t, rec)
		local model = me.model
		if me.chopping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 90, 60))
		me.chopping = true
		S.hold(me, 2.6)
		local O = S.ground(G.pos(me))
		local d = G.flatDir(O, G.pos(t))
		me.facing = d
		local L = 16
		local a0, a1 = O + d * 2, O + d * (2 + L)
		S.say(model, "AAAAAH...", c, 0.8)
		S.pose(model, "Head", CFrame.Angles(math.rad(-35), 0, 0), 0.4)
		S.pose(model, "Jaw", CFrame.Angles(math.rad(65), 0, 0), 0.4)
		for i = 1, 4 do
			S.warn(a0 + d * (L * (i - 0.5) / 4), 2.6, 0.85, c)
		end
		local cracks = {}
		S.seq({
			-- l'accetta cala
			{ 0.85, function()
				if not (me.alive and S.alive(rec) and model.Parent) then
					return
				end
				S.pose(model, "Head", CFrame.Angles(math.rad(30), 0, 0), 0.08)
				S.pose(model, "Jaw", CFrame.new(), 0.08)
				S.show("label", a0 + d * 4 + UP * 6, { tx = "CIAC!", c = c, size = 1.3 })
				S.fx("quake", { pos = a0 + d * 3, r = 5 })
				S.shake(a0, 0.5)
				S.line(me, a0, a1, 2.6, 11 * k, { knock = 20, stun = 0.4, fx = item.fx, bag = rec })
				-- la crepa nel terreno, a zig-zag
				for i = 1, 4 do
					local p = a0 + d * (L * (i - 0.5) / 4) + Vector3.new(-d.Z, 0, d.X) * ((i % 2 == 0) and 0.6 or -0.6)
					cracks[i] = S.part({ size = Vector3.new(0.7, 0.15, L / 4 + 0.6), color = CRACK, mat = "Slate", life = 2.4,
						cf = S.face(p + UP * 0.08, d) * CFrame.Angles(0, (i % 2 == 0) and 0.25 or -0.25, 0) })
				end
			end },
			-- la crepa trema (avviso)
			{ 1.15, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(a0 + d * (L / 2) + UP * 3, "CRAC... CRAC...", ROCK, 0.6)
				S.anim(0.6, function(a)
					for i = 1, 4 do
						local p = cracks[i]
						if p and p.Parent then
							p.Color = CRACK:Lerp(c, a * (0.5 + 0.5 * math.sin(a * 40)))
						end
					end
				end)
			end },
			-- la crepa scoppia
			{ 1.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				for i = 1, 4 do
					S.show("props", a0 + d * (L * (i - 0.5) / 4) + UP, { c = ROCK, n = 3, mode = "cube" })
				end
				S.line(me, a0, a1, 2.4, 4 * k, { knock = 10, up = 16, fx = item.fx, bag = rec })
				S.pose(model, "Head", CFrame.new(), 0.3)
				for i = 1, 4 do
					if cracks[i] then
						S.fade(cracks[i], 0.5)
					end
				end
			end },
			{ 2.4, function()
				me.chopping = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 20,
				pause = 2.2,
				next = G.now() + 0.5,
				fn = function(me, t)
					return hatchet(me, t, rec)
				end,
			}
		end,
	}
end
