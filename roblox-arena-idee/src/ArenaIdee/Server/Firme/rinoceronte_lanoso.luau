-- RINOCERONTE LANOSO (stella R, mount): carichi col rinoceronte peloso lasciando la scia di ghiaccio, come
-- sempre. Ogni tanto pero' si ferma e sbuffa forte nel freddo, "BRRR... SBUFF!": la nuvoletta del fiato
-- gela all'istante e diventa un GEMELLO DI GHIACCIO del rinoceronte, trasparente e luccicante. Il gemello
-- scivola sul ghiaccio dritto verso il nemico come su una pista (la corsia d'avviso), "SCIVOLAAA!", lo
-- travolge, poi va in testacoda, si ribalta e si frantuma in cubetti: "CRASH!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local FROST = Color3.fromRGB(235, 250, 255)

	local function twin(me, t, rec)
		local model = me.model
		if rec.gemelloBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.gemelloBusy = true
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, ICE)
		S.hold(me, 2.4)
		local h = S.height(model)
		local mcf = S.cf(model)
		local A = S.ground(G.pos(me))
		local lift = mcf.Position.Y - A.Y
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local Q = A + side * math.max(3.5, h * 0.9)
		local q = G.flatDir(Q, P)
		if q.Magnitude < 0.1 then
			q = d
		end
		local E = P + q * 2
		S.say(model, "BRRR... SBUFF!", ICE, 0.7)
		S.fx("cloud", { c = FROST, pos = A + d * 2 + UP * h * 0.6, r = 2.5, time = 0.6 })
		-- il gemello: copia del modello, tutta di ghiaccio
		local copy = S.model(item, { height = h })
		for _, p in ipairs(copy:GetDescendants()) do
			if p:IsA("BasePart") and p.Transparency < 1 then
				p.Material = Enum.Material.Ice
				p.Color = p.Color:Lerp(ICE, 0.75)
				p.Transparency = 0.3
				p.CanCollide = false
			end
		end
		local st = { pos = Q, yaw = 0, roll = 0 }
		local function put()
			if copy.Parent then
				S.place(copy, CFrame.lookAt(st.pos + UP * lift, st.pos + UP * lift + q) * CFrame.Angles(0, st.yaw, st.roll))
			end
		end
		put()
		S.remove(copy, 2.6)
		S.fx("spawn", { c = ICE, pos = Q, r = 3 })
		S.show("sparkle", copy, { c = FROST, n = 10 })
		local D = (Vector3.new(E.X, 0, E.Z) - Vector3.new(Q.X, 0, Q.Z)).Magnitude
		for i = 1, 3 do
			S.warn(Q + q * (D * i / 3), 3, 1.0, c)
		end
		S.seq({
			{ 0.35, function()
				S.say(copy, "CRICK! UN GEMELLO!", FROST, 0.6)
			end },
			{ 1.0, function()
				if not (S.alive(rec) and me.alive and copy.Parent) then
					return
				end
				S.say(copy, "SCIVOLAAA!", ICE, 0.6)
				local seen = {}
				local last = st.pos
				S.anim(0.5, function(a)
					st.pos = Q:Lerp(E, S.ease.inOut(a))
					put()
					if S.alive(rec) and me.alive then
						S.sweep(me, last + UP * 2, st.pos + UP * 2, 2.5, 8 * k, { knock = 22, freeze = 0.5, fx = item.fx, bag = rec }, seen)
					end
					last = st.pos
				end)
				S.warn(E, 4.5, 0.8, c)
			end },
			-- testacoda e ribaltone
			{ 1.5, function()
				S.anim(0.45, function(a)
					st.yaw = a * math.pi * 3
					st.roll = S.ease.out(a) * math.pi * 0.9
					st.pos = E + UP * math.sin(a * math.pi) * 2
					put()
				end)
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", E + UP * 6, { tx = "CRASH!", c = ICE, size = 1.3 })
				S.show("props", E + UP * 2, { c = ICE, n = 12, mode = "cube", dur = 0.8 })
				S.fx("blast", { c = FROST, pos = E, r = 4.5 })
				S.hit(me, E, 4.5, 5 * k, { knock = 12, slow = 1.5, fx = item.fx, bag = rec })
				if copy.Parent then
					copy:Destroy()
				end
			end },
			{ 2.4, function()
				rec.gemelloBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6,
				range = 28,
				pause = 2.4,
				next = G.now() + 0.5,
				fn = function(me, t)
					return twin(me, t, rec)
				end,
			}
		end,
	}
end
