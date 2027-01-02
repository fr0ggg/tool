-- NANOBOT (stella H, summon): la nuvola di robottini rosicchia come sempre. Ogni tanto pero' i nanobot
-- gridano "ASSEMBLAGGIO!": dai loro corpi schizzano cubetti luminosi che si montano accanto al nemico in
-- una CHIAVE INGLESE gigante fatta a pixel (sotto si accende il cerchio). La chiave si inclina all'indietro
-- e cade di piatto sul bersaglio: "CLONK!". Poi si smonta in mille pezzetti: "SMONTAGGIO...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(190, 200, 215)
	local GLOW = Color3.fromRGB(60, 190, 255)
	local CUBES = {
		{ 0, 0 }, { 0, 1.1 }, { 0, 2.2 }, { 0, 3.3 }, { 0, 4.4 }, { 0, 5.5 },
		{ -1.1, 6.6 }, { 0, 6.6 }, { 1.1, 6.6 }, { -1.1, 7.7 }, { 1.1, 7.7 },
	}

	local function wrench(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GLOW)
		local P = S.ground(G.pos(t))
		local A = me.pos or P
		local d = G.flatDir(A, P)
		local Q = P - d * 7.2 + UP * 0.6
		local base = CFrame.lookAt(Q, Q + d)
		local st = { th = 0 }
		local function slot(i)
			local o = CUBES[i]
			return base * CFrame.Angles(-st.th, 0, 0) * CFrame.new(o[1], o[2], 0)
		end
		S.say(me.model, "ASSEMBLAGGIO!", c, 0.9)
		S.warn(P, 4.5, 1.5, c)
		S.show("glitch", me.model, { c = c, dur = 0.6 })
		local cubes = {}
		local starts = {}
		for i = 1, #CUBES do
			local src = rec.units[((i - 1) % math.max(1, #rec.units)) + 1]
			local from = (src and src.alive and src.pos) and (src.pos + UP * 2) or (A + UP * 2)
			starts[i] = from
			cubes[i] = S.part({ size = Vector3.new(1.05, 1.05, 1.05), color = (i >= 7) and c or (item.colors[1] or STEEL), neon = i >= 7, mat = "Metal", life = 3, cf = CFrame.new(from) })
		end
		-- i cubetti volano al loro posto, uno dopo l'altro
		S.anim(0.8, function(a)
			for i = 1, #cubes do
				local b = math.clamp(a * 1.6 - (i - 1) * 0.055, 0, 1)
				if cubes[i].Parent then
					local goal = slot(i)
					local p = starts[i]:Lerp(goal.Position, S.ease.out(b)) + UP * (3 * math.sin(b * math.pi))
					cubes[i].CFrame = CFrame.new(p)
				end
			end
		end, function()
			if not (S.alive(rec) and cubes[1].Parent) then
				return
			end
			S.say(cubes[9], "BIP BIP!", c, 0.5)
			-- si inclina all'indietro... e cade in avanti
			S.anim(0.35, function(a)
				st.th = -0.45 * S.ease.out(a)
				for i = 1, #cubes do
					cubes[i].CFrame = slot(i)
				end
			end, function()
				S.anim(0.3, function(a)
					st.th = -0.45 + (math.pi / 2 + 0.45) * a * a
					for i = 1, #cubes do
						cubes[i].CFrame = slot(i)
					end
				end, function()
					if not S.alive(rec) then
						return
					end
					S.show("label", P + UP * 6, { tx = "CLONK!", c = c, size = 1.3 })
					S.shake(P, 1)
					S.fx("thud", { pos = P, r = 3 })
					S.hit(me, P, 4.5, 9 * k, { knock = 25, up = 10, stun = 0.5, fx = item.fx, bag = rec })
					G.after(0.35, function()
						S.show("props", P + UP * 2, { c = item.colors[1] or STEEL, c2 = c, n = 10, mode = "cube" })
						S.say(P + UP * 3, "SMONTAGGIO...", c, 0.7)
						for i = 1, #cubes do
							S.fly(cubes[i], cubes[i].Position, S.ground(P + Vector3.new(math.random(-7, 7), 0, math.random(-7, 7))) + UP * 0.5, 0.45, 3)
							S.fade(cubes[i], 0.5)
						end
					end, "nanobot")
				end)
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 32,
				pause = 0.4,
				next = G.now() + 0.6,
				fn = function(me, t)
					if rec.nanoNext and G.now() < rec.nanoNext then
						return false
					end
					rec.nanoNext = G.now() + 7
					return wrench(me, t, rec)
				end,
			}
		end,
	}
end
