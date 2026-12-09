-- MORSO (stella D, creatura): il mostriciattolo morde come sempre, ma ogni tanto sputa fuori una dentiera
-- gigante che batte "CLACK CLACK" e saltella dietro al nemico piu' vicino. Quando lo raggiunge si ferma, spalanca la
-- bocca (cerchio d'avviso) e GNAC!: lo morde sul sedere, lui vola in aria urlando "AHIA!" e a te torna
-- un po' di vita.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GUM = Color3.fromRGB(235, 110, 130)
	local TOOTH = Color3.fromRGB(250, 250, 240)

	local function denture(u, t, rec)
		if not (u and u.alive and u.model and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local owner = S.owner(rec)
		local k = S.mul(item)
		S.hold(u, 1)
		S.say(u.model, "PTUH!", TOOTH, 0.6)
		local sz = math.clamp(item.size or 1, 0.8, 1.8)
		local gum = G.fxColor(item.fx, item.colors[1] or GUM)
		-- due gengive e otto denti (4 sopra, 4 sotto)
		local jaws = {}
		for j = 1, 2 do
			local g = S.part({ size = Vector3.new(3 * sz, 0.6 * sz, 1.8 * sz), color = gum, life = 4 })
			local teeth = {}
			for i = 1, 4 do
				teeth[i] = S.part({ size = Vector3.new(0.55 * sz, 0.7 * sz, 0.4 * sz), color = item.colors[2] or TOOTH, life = 4 })
			end
			jaws[j] = { g = g, teeth = teeth }
		end
		local face0 = G.flatDir(G.pos(u), G.pos(t))
		local st = { pos = S.ground(G.pos(u) + face0 * 3), face = face0, open = 0 }
		local function place()
			local base = S.face(st.pos + UP * (1 + 0.5 * math.abs(math.sin(G.now() * 12))), st.face)
			for j = 1, 2 do
				local ang = (j == 1) and -st.open or 0
				local hinge = base * CFrame.new(0, 0.6 * sz, 0.9 * sz) * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -0.9 * sz)
				local y = (j == 1) and 0.3 * sz or -0.3 * sz
				local jcf = hinge * CFrame.new(0, (j == 1) and 0 or -1.2 * sz, 0)
				jaws[j].g.CFrame = jcf * CFrame.new(0, y, 0)
				for i = 1, 4 do
					jaws[j].teeth[i].CFrame = jcf * CFrame.new((i - 2.5) * 0.7 * sz, (j == 1) and -0.4 * sz or 0.4 * sz, -0.6 * sz)
				end
			end
		end
		local function cleanup()
			for j = 1, 2 do
				S.fade(jaws[j].g, 0.3)
				for i = 1, 4 do
					S.fade(jaws[j].teeth[i], 0.3)
				end
			end
		end
		S.fx("poof", { pos = st.pos + UP, r = 2, c = TOOTH })
		S.say(st.pos + UP * 2, "CLACK CLACK!", TOOTH, 1)
		-- 1) insegue saltellando e battendo i denti
		S.anim(1.1, function(a, dt)
			if not (u.alive and t.alive) then
				return
			end
			local goal = G.pos(t) - G.flatDir(st.pos, G.pos(t)) * 2
			local d = Vector3.new(goal.X - st.pos.X, 0, goal.Z - st.pos.Z)
			if d.Magnitude > 0.5 then
				st.face = d.Unit
				st.pos = S.ground(st.pos + d.Unit * math.min(d.Magnitude, dt * 32))
			end
			st.open = 0.35 + math.sin(a * 40) * 0.35
			place()
		end, function()
			if not (u.alive and t.alive) then
				cleanup()
				return
			end
			-- 2) si ferma, mira bloccata, bocca spalancata
			local p = S.ground(G.pos(t))
			st.face = G.flatDir(st.pos, p)
			S.warn(p, 2.6 * sz, 0.6, gum)
			S.anim(0.6, function(a)
				st.open = 0.3 + 0.9 * S.ease.out(a)
				place()
			end, function()
				-- 3) GNAC!
				S.anim(0.1, function(a)
					st.pos = st.pos:Lerp(p - st.face * 0.5, a)
					st.open = 1.2 * (1 - a)
					place()
				end)
				if u.alive then
					S.show("label", p + UP * 3, { tx = "GNAC!", c = TOOTH })
					local _, list = S.hit(u, p, 2.6 * sz, 7 * k, { knock = 20, up = 55, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.say(G.pos(list[i].u) + UP * 4, "AHIA!", Color3.fromRGB(255, 220, 220), 1)
					end
					if list and #list > 0 and owner and owner.alive then
						G.heal(owner, 4 * k, owner)
						S.fx("heal", { amt = math.floor(4 * k), pos = G.pos(owner) })
					end
				end
				G.after(0.5, cleanup, "morso")
			end)
		end)
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 5,
				range = 30,
				pause = 1,
				fn = function(me, t)
					return denture(me, t, rec)
				end,
			}
		end,
	}
end
