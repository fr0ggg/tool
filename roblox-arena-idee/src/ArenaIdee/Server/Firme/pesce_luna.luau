-- PESCE LUNA (stella P, summon): il pesce luna enorme e lentissimo fa da muro come sempre. Ogni tanto pero'
-- si ferma e sventola le sue due pinne grandi come ventagli: "SFLAP... SFLAP...", e ogni sventolata
-- manda un'onda che rallenta il nemico (il cerchio avvisa). Poi "ABBRACCIONE!": le pinne si allungano
-- come braccia fino a lui, si chiudono intorno (cerchio) e lo stringono "SQUIZ!" tra i cuoricini, cosi'
-- forte che lo fanno volare via. Il pesce luna sorride beato: "CHE TENEREZZA...".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(190, 195, 200)
	local SEA = Color3.fromRGB(110, 180, 230)
	local HEART = Color3.fromRGB(255, 120, 160)

	local function hug(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cF = item.colors[1] or GREY
		local c = G.fxColor(item.fx, SEA)
		S.hold(me, 2.9)
		local L = 3
		local fins = {
			S.part({ shape = "Ball", size = Vector3.new(0.5, 3.4, 2.6), color = cF, mat = "SmoothPlastic", life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.5, 3.4, 2.6), color = cF, mat = "SmoothPlastic", life = L }),
		}
		local P = S.ground(G.pos(t))
		local f = G.flatDir(me.pos, P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		-- flap = sventolata (radianti), reach = quanto si allungano verso il nemico (0..1)
		local st = { flap = 0, reach = 0, close = 0 }
		S.loop(function(dt, tt)
			if not (fins[1].Parent and model.Parent) then
				return false
			end
			local o = me.pos + UP * 1.5
			local frame = CFrame.lookAt(o, o + f)
			local dist = (P - S.ground(me.pos)).Magnitude
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local shoulder = frame * CFrame.new(s * 2.4, 0, 0)
				local len = 3.4 + st.reach * dist
				local swing = s * (st.close * 0.35 - st.flap)
				local cf = shoulder * CFrame.Angles(0, swing, 0) * CFrame.Angles(0, 0, s * 0.3 * (1 - st.reach))
				fins[i].Size = Vector3.new(0.5, 3.4, 2.6 + st.reach * dist)
				fins[i].CFrame = cf * CFrame.new(s * 0.2, 0, -(len - 3.4) / 2)
			end
			return true
		end, L)
		S.say(model, "SFLAP... SFLAP...", cF, 0.9)
		S.warn(P, 4, 1.25, c)
		local function flap(n)
			if not (S.alive(rec) and t.alive and fins[1].Parent) then
				return
			end
			S.anim(0.3, function(a)
				st.flap = math.sin(a * math.pi) * 0.9
			end)
			S.fx("cone", { c = SEA, dir = f, from = me.pos + UP, range = (P - me.pos).Magnitude + 3 })
			S.show("ring", P + UP * 0.4, { c = SEA, r = 4, dur = 0.4 })
			S.hit(me, P, 4, 2 * k, { knock = 3, slow = 1.5, fx = item.fx, bag = rec })
		end
		S.seq({
			{ 0.6, function() flap(1) end },
			{ 1.2, function() flap(2) end },
			{ 1.3, function()
				if not (S.alive(rec) and t.alive) then
					return
				end
				P = S.ground(G.pos(t))
				f = G.flatDir(me.pos, P)
				if f.Magnitude < 0.1 then
					f = Vector3.new(0, 0, -1)
				end
				S.say(model, "ABBRACCIONE!", HEART, 0.8)
				S.warn(P, 4, 0.75, HEART)
				S.anim(0.4, function(a)
					st.reach = S.ease.out(a)
				end)
			end },
			{ 2.05, function()
				if not (S.alive(rec) and fins[1].Parent) then
					return
				end
				S.anim(0.15, function(a)
					st.close = a
				end)
				S.show("label", P + UP * 6, { tx = "SQUIZ!", c = HEART, size = 1.3 })
				S.show("glyphs", P + UP * 3, { tx = "♥", c = HEART, mode = "rise", n = 6 })
				S.hit(me, P, 4, 9 * k, { knock = 6, up = 45, fx = item.fx, bag = rec })
			end },
			{ 2.4, function()
				S.anim(0.4, function(a)
					st.reach = 1 - a
					st.close = 1 - a
				end)
				S.say(model, "CHE TENEREZZA...", cF, 0.6)
			end },
			{ 2.85, function()
				S.fade(fins[1], 0.15)
				S.fade(fins[2], 0.15)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 22,
				pause = 2.8,
				fn = function(me, t)
					return hug(me, t, rec)
				end,
			}
		end,
	}
end
